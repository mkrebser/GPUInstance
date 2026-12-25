Shader "Instanced/instancemeshuv_Cutout"
{
	Properties
	{
		[MainTexture] _MainTex("Albedo (RGB)", 2D) = "white" {}
		_Intensity("Intensity", Range(0, 3)) = 1.0
		_Cutoff("Alpha cutoff", Range(0,1)) = 0.5
	}
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "Queue"="AlphaTest" "RenderType"="TransparentCutout" }
        Pass
        {
            Name "UniversalForwardOnly"
            Tags { "LightMode"="UniversalForwardOnly" }
            HLSLPROGRAM
            #pragma target 5.0
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma multi_compile_local _ GPUINSTANCE_DRAW
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile_fragment _ _SHADOWS_SOFT
            #pragma multi_compile _ _ADDITIONAL_LIGHTS
            #pragma multi_compile _ _CLUSTER_LIGHT_LOOP
            #define ANIMATED_UV 1
            #define CUTOUT 1
            #define INTENSITY 1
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
            #pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW
            #define ANIMATED_UV 1
            #define CUTOUT 1
            #define INTENSITY 1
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
            #define ANIMATED_UV 1
            #define CUTOUT 1
            #define INTENSITY 1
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
            #define ANIMATED_UV 1
            #define CUTOUT 1
            #define INTENSITY 1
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
            #define ANIMATED_UV 1
            #define CUTOUT 1
            #define INTENSITY 1
            #define GPU_MOTION 1
            #include "gpuinstance_includes.cginc"
            ENDHLSL
        }
    }
}
