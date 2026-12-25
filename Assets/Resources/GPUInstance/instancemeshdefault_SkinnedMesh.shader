Shader "Instanced/instancemeshdefault_SkinnedMesh"
{
  Properties
  {
    _Color("Color", Color) = (1,1,1,1)
    [MainTexture] _MainTex("Albedo (RGB)", 2D) = "white" {}
    _Glossiness("Smoothness", Range(0,1)) = 0.5
    _SpecGlossMap("Roughness Map", 2D) = "white" {}
    _Metallic("Metallic", Range(0,1)) = 0.0
    _MetallicGlossMap("Metallic", 2D) = "white" {}
    _BumpMap("Normal Map", 2D) = "bump" {}
  }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "Queue"="Geometry" "RenderType"="Opaque" }
        Pass
        {
            Name "UniversalForwardOnly"
            Tags { "LightMode"="UniversalForwardOnly" }
            HLSLPROGRAM
            #pragma target 5.0
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_local _ GPUINSTANCE_DRAW
            #pragma multi_compile_local Blend1 Blend2 Blend3 Blend4
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile_fragment _ _SHADOWS_SOFT
            #pragma multi_compile _ _ADDITIONAL_LIGHTS
            #pragma multi_compile _ _CLUSTER_LIGHT_LOOP
            #define SKINNED 1
            #define NORMAL_MAP 1
            #define PBR_MAPS 1
            #include "gpuinstance_includes.cginc"
            ENDHLSL
        }
        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode"="ShadowCaster" }
            ColorMask 0
            HLSLPROGRAM
            #pragma target 5.0
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_local _ GPUINSTANCE_DRAW
            #pragma multi_compile_local Blend1 Blend2 Blend3 Blend4
            #pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW
            #define SKINNED 1
            #define NORMAL_MAP 1
            #define PBR_MAPS 1
            #define GPU_SHADOW 1
            #include "gpuinstance_includes.cginc"
            ENDHLSL
        }
        Pass
        {
            Name "DepthOnly"
            Tags { "LightMode"="DepthOnly" }
            ColorMask 0
            HLSLPROGRAM
            #pragma target 5.0
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_local _ GPUINSTANCE_DRAW
            #pragma multi_compile_local Blend1 Blend2 Blend3 Blend4
            #define SKINNED 1
            #define NORMAL_MAP 1
            #define PBR_MAPS 1
            #define GPU_DEPTH 1
            #include "gpuinstance_includes.cginc"
            ENDHLSL
        }
        Pass
        {
            Name "DepthNormalsOnly"
            Tags { "LightMode"="DepthNormalsOnly" }
            HLSLPROGRAM
            #pragma target 5.0
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_local _ GPUINSTANCE_DRAW
            #pragma multi_compile_local Blend1 Blend2 Blend3 Blend4
            #define SKINNED 1
            #define NORMAL_MAP 1
            #define PBR_MAPS 1
            #define GPU_NORMALS 1
            #include "gpuinstance_includes.cginc"
            ENDHLSL
        }
        Pass
        {
            Name "MotionVectors"
            Tags { "LightMode"="MotionVectors" }
            ColorMask RG
            HLSLPROGRAM
            #pragma target 5.0
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_local _ GPUINSTANCE_DRAW
            #pragma multi_compile_local Blend1 Blend2 Blend3 Blend4
            #define SKINNED 1
            #define NORMAL_MAP 1
            #define PBR_MAPS 1
            #define GPU_MOTION 1
            #include "gpuinstance_includes.cginc"
            ENDHLSL
        }
    }
}
