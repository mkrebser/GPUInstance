Shader "Instanced/instancemeshuv_Emissive"
{
	Properties
	{
		[MainTexture] _MainTex("Albedo (RGB)", 2D) = "white" {}
		_Intensity("Intensity", Range(0, 3)) = 1.5
	}
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" "Queue"="Transparent" "RenderType"="Transparent" }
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
            #define ANIMATED_UV 1
            #define INTENSITY 1
            #define EMISSIVE 1
            #include "gpuinstance_includes.cginc"
            ENDHLSL
        }
    }
}
