
uniform texture2d image_a;
uniform texture2d image_b;
uniform float transition_time = 0.5;
uniform bool convert_linear = true;
uniform float2 uv_size = float2(2560, 1440);

// position (deprecated)
// uniform string label_position<
//     string label = "Position:";
//     string widget_type = "info";
// > = "center position in uv space";
// uniform float center_x_percent<
//     string label = "center x percent";
//     string widget_type = "slider";
//     float minimum = 0;
//     float maximum = 100;
//     float step = 0.1;
// > = 50;
// uniform float center_y_percent<
//     string label = "center y percent";
//     string widget_type = "slider";
//     float minimum = 0;
//     float maximum = 100;
//     float step = 0.1;
// > = 50;

// shrink amount (deprecated)
// uniform string label_shrink<
//     string label = "Shrink:";
//     string widget_type = "info";
// > = "shrink amount";
// uniform float shrink_amount<
//     string label = "shrink amount";
//     string widget_type = "slider";
//     float minimum = 0;
//     float maximum = 10.0;
//     float step = 0.001;
// > = 1.0;
// uniform float power<
//     string label = "power ramp";
//     string widget_type = "slider";
//     float minimum = 0.01;
//     float maximum = 10.0;
//     float step = 0.001;
// > = 1.0;

uniform bool grow< 
    string label = "grow instead of shrink";
    string widget_type = "checkbox";
> = false;

// transform to calculate shrinked uv from 
uniform int corner_x<
    string label = "top left corner X";
    string widget_type = "slider";
    int minimum = 0;
    int maximum = 3840;
    int step = 1;
> = 0;
uniform int corner_y<
    string label = "top left corner Y";
    string widget_type = "slider";
    int minimum = 0;
    int maximum = 2160;
    int step = 1;
> = 0;
uniform int width<
    string label = "width";
    string widget_type = "slider";
    int minimum = 0;
    int maximum = 3840;
    int step = 1;
> = 3840;

// easing
uniform string label_bezier<
    string label = "Bezier points:";
    string widget_type = "info";
> = "for easing (x1, y1, x2, y2)";
uniform float bezier_x1<
    string label = "bezier X1";
    string widget_type = "slider";
    float minimum = 0;
    float maximum = 1.0;
    float step = 0.001;
> = 0.0;
uniform float bezier_y1<
    string label = "bezier Y1";
    string widget_type = "slider";
    float minimum = -1.0;
    float maximum = 1.0;
    float step = 0.001;
> = 0.5;
uniform float bezier_x2<
    string label = "bezier X2";
    string widget_type = "slider";
    float minimum = 0;
    float maximum = 1.0;
    float step = 0.001;
> = 0.5;
uniform float bezier_y2<
    string label = "bezier Y2";
    string widget_type = "slider";
    float minimum = -1.0;
    float maximum = 1.0;
    float step = 0.001;
> = 1.0;


/*
float4 mainImage(VertData v_in) : TARGET
{
	float4 a_val = image_a.Sample(textureSampler, v_in.uv);
	float4 b_val = image_b.Sample(textureSampler, v_in.uv);
	float4 rgba = lerp(a_val, b_val, transition_time);
	if (convert_linear)
		rgba.rgb = srgb_nonlinear_to_linear(rgba.rgb);
	return rgba;
}
*/

float cubic_bezier(float t, float x1, float y1, float x2, float y2)
{
    float u = 1.0 - t;
    float tt = t * t;
    float uu = u * u;
    float uuu = uu * u;
    float ttt = tt * t;

    float x = uuu * 0.0 + 3.0 * uu * t * x1 + 3.0 * u * tt * x2 + ttt * 1.0;
    float y = uuu * 0.0 + 3.0 * uu * t * y1 + 3.0 * u * tt * y2 + ttt * 1.0;

    return y;
}

// OBS Transition that shrinks a scene down to a smaller rectangle defined by corner and width, height. 
// setting grow reverses the transition to grow the scene back to full size.
float4 mainImage(VertData v_in) : TARGET
{
    // apply cubic bezier easing to transition_time
    float t = cubic_bezier(transition_time, bezier_x1, bezier_y1, bezier_x2, bezier_y2);
    // turn back time if we are growing
    t = grow ? 1.0 - t : t;

    // final destination uv
    float2 d_uv = v_in.uv;

    // calculate normalized width and height of shrunk scene based on 2560x1440 reference resolution
    // TODO: make this a uniform so we can change the reference resolution and aspect ratio
    float2 resolution = float2(2560.0, 1440.0);
    float aspect_ratio = resolution.x / resolution.y;
    float norm_width = width / resolution.x;
    float norm_height = norm_width / aspect_ratio;
    float2 norm_position = float2(corner_x, corner_y) / resolution;
    float2 center = norm_position + float2(norm_width * 0.5, norm_height * 0.5);

    // transform destination uvs based on position and width/height of shrunk scene
    d_uv = (v_in.uv - norm_position) / norm_width;

    // lerp between v_in.uv and d_uv based on transition_time
    d_uv = lerp(v_in.uv, d_uv, t);

    // Swap To and From scenes if growing
    float4 colA = float4(0.0, 0.0, 0.0, 1.0);
    float4 colB = float4(0.0, 0.0, 0.0, 1.0);
    if (grow)
    {
        colA = image_b.Sample(textureSampler, d_uv);
        colB = image_a.Sample(textureSampler, v_in.uv);
    } else {
        colA = image_a.Sample(textureSampler, d_uv);
        colB = image_b.Sample(textureSampler, v_in.uv);
    }

    float4 col = colA;

    // clip image_a so things outside the bounds dont show over image_b
    if (d_uv.x < 0.0 || d_uv.x > 1.0 || d_uv.y < 0.0 || d_uv.y > 1.0)
        col = colB;

    // can't forget the linear conversion
    if (convert_linear)
		col.rgb = srgb_nonlinear_to_linear(col.rgb);
    
    return col;
}

