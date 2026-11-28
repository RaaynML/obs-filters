sampler_state textureSampler {
	Filter    = Linear;
	AddressU  = Clamp;
	AddressV  = Clamp;
};

uniform float dir_range<
    string label = "Strength";
    string widget_type = "slider";
    float minimum = 0.25;
    float maximum = 16.0;
    float step = 0.025;
> = 1.0 ;

float luma(float3 c)
{
    return dot(c, float3(0.299, 0.587, 0.114));
}

float4 mainImage(VertData v_in) : TARGET
{
    float2 uv = v_in.uv;
    float2 px = uv_pixel_interval;

    float3 nw = image.Sample(textureSampler, uv + float2(-px.x, -px.y)).rgb;
    float3 ne = image.Sample(textureSampler, uv + float2( px.x, -px.y)).rgb;
    float3 sw = image.Sample(textureSampler, uv + float2(-px.x,  px.y)).rgb;
    float3 se = image.Sample(textureSampler, uv + float2( px.x,  px.y)).rgb;
    float4 center = image.Sample(textureSampler, uv);

    float lnw = luma(nw);
    float lne = luma(ne);
    float lsw = luma(sw);
    float lse = luma(se);
    float lc = luma(center.rgb);

    float minL = min(lc, min(min(lnw, lne), min(lsw, lse)));
    float maxL = max(lc, max(max(lnw, lne), max(lsw, lse)));

    float2 dir = float2( -((lnw + lne) - (lsw + lse)), (lnw + lsw) - (lne + lse) );
    float reduce = max( (lnw + lne + lsw + lse) * 0.03125 , 0.0078125 );
    float inv = 1.0 / ( min( abs(dir.x), abs(dir.y) ) + reduce );
    dir = clamp( dir * inv, -(dir_range) , dir_range ) * px;

    float3 a = 0.5 * ( image.Sample( textureSampler, uv + dir * ( 1.0 / 3.0 - 0.5 ) ).rgb + image.Sample( textureSampler, uv + dir * ( 2.0 / 3.0 - 0.5 ) ).rgb );
    float3 b = a * 0.5 + 0.25 * ( image.Sample( textureSampler, uv - dir * 0.5 ).rgb + image.Sample( textureSampler, uv + dir * 0.5 ).rgb);
    float lb = luma(b);

    return float4((lb < minL || lb > maxL) ? a : b, center.a);
}
