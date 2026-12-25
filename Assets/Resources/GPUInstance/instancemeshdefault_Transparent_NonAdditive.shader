Shader "Instanced/instancemeshdefault_Transparent_NonAdditive"
{
	Properties
	{
		[MainTexture] _MainTex("Albedo (RGB)", 2D) = "white" {}
		_Intensity("Intensity", Range(0, 3)) = 1.5
	}
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "Queue"="Transparent" "RenderType"="Transparent" }
        Stencil { Ref 2 Comp NotEqual Pass Replace }
        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite Off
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
            #define INTENSITY 1
            #include "gpuinstance_includes.cginc"
            ENDHLSL
        }
    }
}
