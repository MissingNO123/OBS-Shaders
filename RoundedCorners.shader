uniform float radius<
    string label = "radius (%)";
    string widget_type = "slider";
    float minimum = 0;
    float maximum = 50;
    float step = 0.001;
> = 0.0;

uniform float edge_width<
    string label = "edge width (%)";
    string widget_type = "slider";
    float minimum = 0;
    float maximum = 100;
    float step = 0.001;
> = 0.0;


// SDF of a Box
// https://iquilezles.org/articles/distfunctions2d/
float sdBox( float2 p, float2 b )
{
    float2 d = abs(p)-b;
    return length(max(d,0.0)) + min(max(d.x,d.y),0.0);
}

// SDF of a Rounded Box
// https://iquilezles.org/articles/distfunctions2d/
float sdRoundedBox( float2 p, float2 b, float r )
{
    float d = sdBox(p, b - float2(r,r)) - r;
    return d;
}

float4 mainImage(VertData v_in) : TARGET
{
    float4 col = image.Sample(textureSampler, v_in.uv);
    float aspect = uv_size.x / uv_size.y;
    float2 uv = v_in.uv * float2(aspect, 1.0);
    
    float2 pos = float2((0.5 * aspect), 0.5);
    float2 size = float2((1.0 * aspect), 1.0); 

    // calculate distance to rounded rectangle
    float dist = sdRoundedBox(uv - pos, size * 0.5, radius / 100.0);

    // Apply anti-aliasing
    dist = smoothstep(-edge_width / 100.0, edge_width / 100.0, dist);
    float alpha = 1.0 - dist;

    return float4(col.rgb, alpha);
}