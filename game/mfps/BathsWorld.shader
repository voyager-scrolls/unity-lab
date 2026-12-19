Shader "Baths/WorldTiled"
{
    Properties
    {
        _MainTex ("Albedo", 2D) = "white" {}
        _Color ("Color", Color) = (1,1,1,1)
        _Tiling ("World tiling (m)", Vector) = (1,1,0,0)
        _Mode ("Mapping mode", Float) = 0
        _Glossiness ("Smoothness", Range(0,1)) = 0.12
        _Metallic ("Metallic", Range(0,1)) = 0.0
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        LOD 200
        CGPROGRAM
        #pragma surface surf Standard fullforwardshadows
        #pragma target 3.0

        sampler2D _MainTex;
        fixed4 _Color;
        float4 _Tiling;
        float _Mode;
        half _Glossiness;
        half _Metallic;

        struct Input
        {
            float3 worldPos;
            float3 worldNormal;
        };

        void surf (Input IN, inout SurfaceOutputStandard o)
        {
            float2 uv;
            if (_Mode < 0.5)
            {
                // Floors, ceilings, gallery and vinyl: world XZ.
                uv = IN.worldPos.xz / _Tiling.xy;
            }
            else
            {
                // Vertical surfaces: world height drives V. The along-wall axis
                // is chosen from the world normal so no mesh UVs are used.
                float along = abs(IN.worldNormal.x) > abs(IN.worldNormal.z)
                    ? IN.worldPos.z : IN.worldPos.x;
                float vscale = 1.0;
                if (_Mode < 1.5) vscale = 4.0;          // wall band: one 4 m wall, band at 2.1 m
                else if (_Mode < 2.5) vscale = _Tiling.y; // block/partition: repeating courses
                uv = float2(along / _Tiling.x, IN.worldPos.y / vscale);
            }
            fixed4 c = tex2D(_MainTex, uv) * _Color;
            o.Albedo = c.rgb;
            o.Metallic = _Metallic;
            o.Smoothness = _Glossiness;
            o.Alpha = c.a;
        }
        ENDCG
    }
    FallBack "Diffuse"
}
