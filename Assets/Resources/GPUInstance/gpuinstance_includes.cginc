// Shared vertex deformation for forward, shadow and depth passes.
#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

#ifdef GPU_MOTION
#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/MotionVectorsCommon.hlsl"
StructuredBuffer<float4x4> previousObjects;
StructuredBuffer<float4x4> previousBones;
#endif

CBUFFER_START(UnityPerMaterial)
float4 _MainTex_ST, _BumpMap_ST, _SpecGlossMap_ST, _MetallicGlossMap_ST;
half4 _Color;
half _Glossiness, _Metallic, _Intensity, _Cutoff;
int groupID;
CBUFFER_END

TEXTURE2D(_MainTex); SAMPLER(sampler_MainTex);
TEXTURE2D(_BumpMap); SAMPLER(sampler_BumpMap);
TEXTURE2D(_SpecGlossMap); SAMPLER(sampler_SpecGlossMap);
TEXTURE2D(_MetallicGlossMap); SAMPLER(sampler_MetallicGlossMap);

#if defined(GPUINSTANCE_DRAW)
#define UNITY_INDIRECT_DRAW_ARGS IndirectDrawIndexedArgs
#include "UnityIndirect.cginc"
#include "instance_data.cginc"

StructuredBuffer<int> groupDataBuffer;
StructuredBuffer<int> instanceIDBuffer;
StructuredBuffer<instance_data> transformBuffer;
StructuredBuffer<float4x4> object2WorldBuffer;
StructuredBuffer<float4x4> boneMatricesBuffer;
StructuredBuffer<instance_properties> propertyBuffer;

#ifdef SKINNED
int2 Unpack2(float v)  // TODO: better packing? that is lossless in floats (this only packs integers from 0-999)
{
  float v1 = v / 1000.0;
  return int2((int)(v1), (int)(v - ((int)v1) * 1000));
}
float2 Unpack2f(float v)
{
  int2 res = Unpack2(v);
  return float2(res.x * (1.0 / 999.0), res.y * (1.0 / 999.0));
}


float4x4 SkinMatrix(int id, float4 texcoord1, StructuredBuffer<float4x4> palette)
{
#if Blend1
  int2 bIdx = Unpack2(texcoord1.x);
  int skel_idx = transformBuffer[id].skeletonID; // get skeleton index
  float4x4 bone_vert2world = palette[skel_idx + bIdx.x];
#elif Blend3
  int4 bIdx = int4(Unpack2(texcoord1.x), Unpack2(texcoord1.y));
  float4 bW = float4(Unpack2f(texcoord1.z), Unpack2f(texcoord1.w));
  bW = bW / (bW.x + bW.y + bW.z); // normalize sum (it may not sum to one- but could be close due to loss of precision)
  int skel_idx = transformBuffer[id].skeletonID; // get skeleton index
  float4x4 m0 = palette[skel_idx + bIdx.x];
  float4x4 m1 = palette[skel_idx + bIdx.y];
  float4x4 m2 = palette[skel_idx + bIdx.z];
  float4x4 bone_vert2world = m0 * bW.x + m1 * bW.y + m2 * bW.z;
#elif Blend4
  int4 bIdx = int4(Unpack2(texcoord1.x), Unpack2(texcoord1.y));
  float4 bW = float4(Unpack2f(texcoord1.z), Unpack2f(texcoord1.w));
  bW = bW / (bW.x + bW.y + bW.z + bW.w); // normalize sum (it may not sum to one- but could be close due to loss of precision)
  int skel_idx = transformBuffer[id].skeletonID; // get skeleton index
  float4x4 m0 = palette[skel_idx + bIdx.x];
  float4x4 m1 = palette[skel_idx + bIdx.y];
  float4x4 m2 = palette[skel_idx + bIdx.z];
  float4x4 m3 = palette[skel_idx + bIdx.w];
  float4x4 bone_vert2world = m0 * bW.x + m1 * bW.y + m2 * bW.z + m3 * bW.w;
#else
  // Blend2 is default
  int2 bIdx = Unpack2(texcoord1.x);
  float2 bW = Unpack2f(texcoord1.z);
  bW = bW / (bW.x + bW.y); // normalize sum (it may not sum to one- but could be close due to loss of precision)
  int skel_idx = transformBuffer[id].skeletonID; // get skeleton index
  float4x4 m0 = palette[skel_idx + bIdx.x];
  float4x4 m1 = palette[skel_idx + bIdx.y];
  float4x4 bone_vert2world = m0 * bW.x + m1 * bW.y;
#endif


    return bone_vert2world;
}
#endif
#endif

struct Attributes
{
    float4 positionOS : POSITION;
    float3 normalOS : NORMAL;
    float4 tangentOS : TANGENT;
    float2 uv : TEXCOORD0;
    float4 bones : TEXCOORD1;
    uint instanceID : SV_InstanceID;
};

struct Varyings
{
    float4 positionCS : SV_POSITION;
    float3 positionWS : TEXCOORD0;
    half3 normalWS : TEXCOORD1;
    half4 tangentWS : TEXCOORD2;
    float4 uv : TEXCOORD3;
    half4 tint : TEXCOORD4;
    #ifdef GPU_MOTION
        float4 currentCS : TEXCOORD5;
        float4 previousCS : TEXCOORD6;
    #endif
};

#ifdef GPU_SHADOW
float3 _LightDirection;
float3 _LightPosition;
#endif

Varyings Vert(Attributes v)
{
    Varyings o = (Varyings)0;
    o.uv = float4(TRANSFORM_TEX(v.uv, _MainTex), v.uv);
    o.tint = 1;
    #ifdef SKINNED
        o.tint = _Color;
    #endif
    #ifdef GPUINSTANCE_DRAW
        InitIndirectDrawArgs(0);
        uint index = groupDataBuffer[groupID - 1] + GetIndirectInstanceID(v.instanceID);
        int id = instanceIDBuffer[index];
        #ifdef SKINNED
            float4x4 model = SkinMatrix(id, v.bones, boneMatricesBuffer);
            o.normalWS = normalize(mul((float3x3)model, v.normalOS));
        #else
            float4x4 model = object2WorldBuffer[o2w_index(id)];
            o.normalWS = normalize(mul(v.normalOS, (float3x3)object2WorldBuffer[w2o_index(id)]));
            int prop = transformBuffer[id].propertyID;
            if (prop > 0)
            {
                instance_properties data = propertyBuffer[prop];
                uint c = data.color;
                o.tint = float4(c >> 24, (c >> 16) & 255, (c >> 8) & 255, c & 255) / 255.0;
                #ifdef ANIMATED_UV
                    o.uv.xy = o.uv.xy * data.tiling + data.offset;
                #endif
            }
        #endif
        o.positionWS = mul(model, v.positionOS).xyz;
        o.tangentWS = half4(mul((float3x3)model, v.tangentOS.xyz), v.tangentOS.w);
    #else
        o.positionWS = TransformObjectToWorld(v.positionOS.xyz);
        o.normalWS = TransformObjectToWorldNormal(v.normalOS);
        o.tangentWS = half4(TransformObjectToWorldDir(v.tangentOS.xyz), v.tangentOS.w * GetOddNegativeScale());
    #endif
    #ifdef GPU_SHADOW
        float3 lightDir = _LightDirection;
        #ifdef _CASTING_PUNCTUAL_LIGHT_SHADOW
            lightDir = normalize(_LightPosition - o.positionWS);
        #endif
        o.positionCS = ApplyShadowClamping(TransformWorldToHClip(ApplyShadowBias(o.positionWS, o.normalWS, lightDir)));
    #else
        o.positionCS = TransformWorldToHClip(o.positionWS);
    #endif
    #ifdef GPU_MOTION
        #ifdef GPUINSTANCE_DRAW
            #ifdef SKINNED
                float4x4 previous = SkinMatrix(id, v.bones, previousBones);
            #else
                float4x4 previous = previousObjects[id];
            #endif
            float4 oldPosition = previous._44 == 0 ? float4(o.positionWS, 1) : mul(previous, v.positionOS);
        #else
            float4 oldPosition = mul(UNITY_PREV_MATRIX_M, v.positionOS);
        #endif
        o.currentCS = mul(_NonJitteredViewProjMatrix, float4(o.positionWS, 1));
        o.previousCS = mul(_PrevViewProjMatrix, oldPosition);
    #endif
    return o;
}

half4 Frag(Varyings i) : SV_Target
{
    half4 c = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, i.uv.xy) * i.tint;
    #ifdef CUTOUT
        clip(c.a - _Cutoff);
    #endif
    #ifdef GPU_MOTION
        return half4(CalcNdcMotionVectorFromCsPositions(i.currentCS, i.previousCS), 0, 0);
    #endif
    #if defined(GPU_SHADOW) || defined(GPU_DEPTH)
        return 0;
    #endif
    half3 normalWS = normalize(i.normalWS);
    #ifdef NORMAL_MAP
        half3 tangent = SafeNormalize(i.tangentWS.xyz);
        half3 bitangent = cross(normalWS, tangent) * i.tangentWS.w;
        half3 normal = UnpackNormal(SAMPLE_TEXTURE2D(_BumpMap, sampler_BumpMap, TRANSFORM_TEX(i.uv.zw, _BumpMap)));
        normalWS = normalize(mul(normal, half3x3(tangent, bitangent, normalWS)));
    #endif
    #ifdef GPU_NORMALS
        return half4(normalWS, 0);
    #endif
    #ifdef INTENSITY
        c.rgb *= _Intensity;
    #endif
    #ifdef EMISSIVE
        return c;
    #endif
    InputData input = (InputData)0;
    input.positionWS = i.positionWS;
    input.normalWS = normalWS;
    input.viewDirectionWS = GetWorldSpaceNormalizeViewDir(i.positionWS);
    input.shadowCoord = TransformWorldToShadowCoord(i.positionWS);
    input.bakedGI = SampleSH(normalWS);
    input.shadowMask = half4(1,1,1,1);
    input.normalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(i.positionCS);
    SurfaceData surface = (SurfaceData)0;
    surface.albedo = c.rgb;
    surface.alpha = c.a;
    surface.occlusion = 1;
    surface.normalTS = half3(0,0,1);
    #ifdef PBR_MAPS
        surface.metallic = _Metallic * SAMPLE_TEXTURE2D(_MetallicGlossMap, sampler_MetallicGlossMap, TRANSFORM_TEX(i.uv.zw, _MetallicGlossMap)).r;
        surface.smoothness = _Glossiness * SAMPLE_TEXTURE2D(_SpecGlossMap, sampler_SpecGlossMap, TRANSFORM_TEX(i.uv.zw, _SpecGlossMap)).a;
    #endif
    half4 outputColor = UniversalFragmentPBR(input, surface);
    outputColor.a = c.a;
    return outputColor;
}
