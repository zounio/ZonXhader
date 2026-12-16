// ZonXhader | SDR, display-referred RGB. No depth or external includes.
uniform float Grade <
    ui_type = "slider"; ui_label = "Overall mix";
    ui_min = 0.0; ui_max = 1.0; ui_step = 0.01;
> = 1.0;
uniform float Sky <
    ui_type = "slider"; ui_label = "Sky blue";
    ui_tooltip = "Cools pale blues and haze. Lower if gray surfaces pick up blue.";
    ui_min = 0.0; ui_max = 1.25; ui_step = 0.01;
> = 0.95;
uniform float ColorPop <
    ui_type = "slider"; ui_label = "Murals and foliage";
    ui_tooltip = "Brightens green and gold foliage and enriches paint colors. Works by color, including on the HUD.";
    ui_min = 0.0; ui_max = 1.5; ui_step = 0.01;
> = 1.15;
uniform float CoolBlack <
    ui_type = "slider"; ui_label = "Cool dark paint";
    ui_min = 0.0; ui_max = 1.25; ui_step = 0.01;
> = 0.90;
uniform float Detail <
    ui_type = "slider"; ui_label = "Fine detail";
    ui_min = 0.0; ui_max = 1.0; ui_step = 0.01;
> = 0.42;
uniform float Clarity <
    ui_type = "slider"; ui_label = "Local contrast";
    ui_min = 0.0; ui_max = 0.70; ui_step = 0.01;
> = 0.28;

uniform float Sunlit <
    ui_type = "slider"; ui_label = "Sunlit skin";
    ui_tooltip = "Highlight treatment for bright warm tones. Lower for brighter highlights.";
    ui_min = 0.0; ui_max = 1.0; ui_step = 0.01;
> = 1.0;

uniform float NeutralBalance <
    ui_type = "slider"; ui_label = "Neutral surfaces";
    ui_tooltip = "Reduces excess blue on muted surfaces while retaining contrast. Lower to keep more of the cool tint.";
    ui_min = 0.0; ui_max = 1.0; ui_step = 0.01;
> = 0.90;

uniform float ShadeSkin <
    ui_type = "slider"; ui_label = "Shaded skin";
    ui_tooltip = "Eases red-orange in shadowed skin without reducing sharpness. Similar warm colors can also be affected.";
    ui_min = 0.0; ui_max = 1.0; ui_step = 0.01;
> = 0.36;

uniform float WaterMix <
    ui_type = "slider"; ui_label = "Coastal water";
    ui_tooltip = "Adjusts bright cyan water and other surfaces with similar colors.";
    ui_min = 0.0; ui_max = 1.0; ui_step = 0.01;
> = 1.0;

uniform float Backlight <
    ui_type = "slider"; ui_label = "Backlit shadows";
    ui_tooltip = "Reveal detail inside broad shadows surrounded by daylight. Black stays black.";
    ui_min = 0.0; ui_max = 1.0; ui_step = 0.01;
> = 0.75;
uniform float SoftWhite <
    ui_type = "slider"; ui_label = "White fabric";
    ui_tooltip = "Soften broad bright whites while retaining texture. Also affects similar white objects.";
    ui_min = 0.0; ui_max = 1.0; ui_step = 0.01;
> = 0.72;

texture2D ZonXhaderFrame : COLOR;
sampler2D ZonXhaderSample {
    Texture = ZonXhaderFrame;
    MinFilter = LINEAR; MagFilter = LINEAR; MipFilter = POINT;
    AddressU = CLAMP; AddressV = CLAMP;
};

void ZonXhaderVS(uint id : SV_VertexID, out float4 pos : SV_Position, out float2 uv : TEXCOORD0)
{
    uv = float2(id == 2 ? 2.0 : 0.0, id == 1 ? 2.0 : 0.0);
    pos = float4(uv * float2(2.0, -2.0) + float2(-1.0, 1.0), 0.0, 1.0);
}

float ZonXhaderLuma(float3 c)
{
    return dot(c, float3(0.2126, 0.7152, 0.0722));
}

float ZonXhaderRing(float2 uv, float2 d)
{
    float2 q = float2(d.x, -d.y);
    float3 sum = tex2D(ZonXhaderSample, uv + d).rgb + tex2D(ZonXhaderSample, uv - d).rgb
               + tex2D(ZonXhaderSample, uv + q).rgb + tex2D(ZonXhaderSample, uv - q).rgb;
    return ZonXhaderLuma(sum) * 63.75;
}

// A small aspect-correct grid estimates the local lighting independently of the grade.
// R = near-white backlight coverage, G = deep shade, B = near-white coverage, A = mid/dark coverage.
#define ZX_H 68
#define ZX_W ((BUFFER_WIDTH * ZX_H + BUFFER_HEIGHT / 2) / BUFFER_HEIGHT)
texture2D ZXMeter { Width = ZX_W; Height = ZX_H; Format = RGBA8; };
sampler2D ZXMeterRead {
    Texture = ZXMeter; AddressU = CLAMP; AddressV = CLAMP;
    MinFilter = LINEAR; MagFilter = LINEAR; MipFilter = POINT;
};
texture2D ZXLight { Width = ZX_W; Height = ZX_H; Format = RGBA8; };
sampler2D ZXLightRead {
    Texture = ZXLight; AddressU = CLAMP; AddressV = CLAMP;
    MinFilter = LINEAR; MagFilter = LINEAR; MipFilter = POINT;
};

float4 ZXMeasure(float4 pos : SV_Position, float2 uv : TEXCOORD0) : SV_Target
{
    float2 cell = 1.0 / float2(ZX_W, ZX_H);
    float4 tally = 0.0;
    [unroll] for (int j = 0; j < 4; ++j) {
        [unroll] for (int i = 0; i < 4; ++i) {
            float2 offset = (float2(i, j) - 1.5) * 0.25 * cell;
            float3 tap = tex2Dlod(ZonXhaderSample, float4(uv + offset, 0.0, 0.0)).rgb * 255.0;
            float y = ZonXhaderLuma(tap);
            float span = max(tap.r, max(tap.g, tap.b)) - min(tap.r, min(tap.g, tap.b));
            tally += float4(smoothstep(191.0, 231.0, y) * (1.0 - smoothstep(13.0, 37.0, span)),
                            1.0 - smoothstep(25.0, 59.0, y),
                            smoothstep(193.0, 229.0, y) * (1.0 - smoothstep(11.0, 33.0, span)),
                            1.0 - smoothstep(98.0, 185.0, y));
        }
    }
    return tally / 16.0;
}

texture2D ZXRow { Width = ZX_W; Height = ZX_H; Format = RGBA8; };
sampler2D ZXRowRead {
    Texture = ZXRow; AddressU = CLAMP; AddressV = CLAMP;
    MinFilter = LINEAR; MagFilter = LINEAR; MipFilter = POINT;
};

float4 ZXHorizontal(float4 pos : SV_Position, float2 uv : TEXCOORD0) : SV_Target
{
    float4 row = 0.0;
    [unroll] for (int i = -7; i < 7; ++i) {
        float2 delta = float2((float(i) * 2.0 + 1.0) / float(ZX_W), 0.0);
        row += tex2Dlod(ZXMeterRead, float4(uv + delta, 0.0, 0.0));
    }
    return row / 14.0;
}

float4 ZXSurround(float4 pos : SV_Position, float2 uv : TEXCOORD0) : SV_Target
{
    float2 cell = 1.0 / float2(ZX_W, ZX_H);
    // Separable broad window. Sample daylight above and around a dark area.
    float4 wide = 0.0;
    [unroll] for (int j = -7; j < 7; ++j) {
        float2 delta = float2(0.0, (float(j) * 2.0 + 1.0) * cell.y);
        wide += tex2Dlod(ZXRowRead, float4(uv + delta, 0.0, 0.0));
    }
    wide /= 14.0;
    float2 localCover = 0.0;
    [unroll] for (int v = -1; v <= 1; ++v) {
        [unroll] for (int u = -1; u <= 1; ++u) {
            localCover += tex2Dlod(ZXMeterRead, float4(uv + float2(u,v) * 1.5 * cell, 0.0, 0.0)).gb;
        }
    }
    return float4(wide.r, localCover / 9.0, wide.a);
}

float4 ZonXhaderPS(float4 pos : SV_Position, float2 uv : TEXCOORD0) : SV_Target
{
    float4 src = tex2D(ZonXhaderSample, uv);
    float3 c = src.rgb * 255.0;
    float y = ZonXhaderLuma(c);
    float chroma = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
    float warm = c.r - c.b;

    // Mild contrast with the endpoints pinned. Reduce amber in neutral shadows.
    float tone = (-3.0 * smoothstep(0.0, 26.0, y) + 10.0 * smoothstep(41.0, 158.0, y))
               * (1.0 - smoothstep(211.0, 255.0, y));
    float dark = smoothstep(4.0, 32.0, y) * (1.0 - smoothstep(42.0, 105.0, y));
    float neutral = 1.0 - smoothstep(9.0, 22.0, chroma);
    float3 rgb = c + tone + dark * neutral * CoolBlack * float3(-1.2, 4.5, 12.5);
    float brown = smoothstep(11.0, 26.0, warm) * smoothstep(5.5, 15.0, c.r - c.g) * (1.0 - smoothstep(39.0, 74.0, c.r - c.g));
    rgb -= CoolBlack * brown * (1.0 - smoothstep(56.0, 106.0, y)) * float3(11.0, 7.0, 2.0);
    rgb.b += 7.0 * smoothstep(85.0, 185.0, y) * (1.0 - smoothstep(220.0, 255.0, y));

    // Favor muted colors. Roll off the boost on saturated reds and bright yellows.
    float vivid = smoothstep(7.0, 42.0, chroma) * (1.0 - smoothstep(78.0, 195.0, chroma));
    float red = smoothstep(20.0, 100.0, c.r - max(c.g, c.b));
    float green = smoothstep(9.0, 40.0, c.g - c.b) * (1.0 - smoothstep(8.0, 34.0, c.r - c.g))
                * (1.0 - smoothstep(102.0, 178.0, y));
    float3 pop = (c - y) * (0.27 * vivid * (1.0 - 0.70 * red) * (1.0 - 0.6 * green) * (1.0 - 0.65 * smoothstep(122.0, 187.0, y)) + 0.045 * red);
    pop += green * float3(3.5, 10.5, 5.5);
    float gold = smoothstep(27.0, 51.0, c.g - c.b) * (1.0 - smoothstep(19.0, 42.0, c.r - c.g)) * (1.0 - smoothstep(102.0, 160.0, y));
    pop += gold * float3(-4.0, 0.5, 6.0);
    pop += red * float3(3.5, -6.0, 1.0);
    float mural = smoothstep(48.0, 120.0, chroma) * smoothstep(43.0, 135.0, y) * (1.0 - smoothstep(167.0, 216.0, y));
    pop += mural * (0.105 * (c - y) + 2.5);
    rgb += ColorPop * pop;

    // Pale daylight and the blue-gray horizon. Fade out on warm architecture and whites.
    float air = smoothstep(39.0, 75.0, y) * (1.0 - smoothstep(195.0, 229.0, y))
              * (1.0 - smoothstep(2.0, 27.0, warm)) * (1.0 - smoothstep(44.0, 90.0, chroma))
              * (1.0 - smoothstep(1.0, 20.0, c.r - c.g));
    float mid = smoothstep(66.0, 155.0, y) * (1.0 - smoothstep(158.0, 225.0, y));
    float3 blue = float3(-30.0 * mid, 8.0 - 24.0 * mid, 23.0 - 13.0 * mid);
    float chrome = (1.0 - smoothstep(9.0, 29.0, warm)) * smoothstep(10.0, 32.0, c.b - c.r) * (1.0 - smoothstep(95.0, 185.0, y));
    rgb = lerp(rgb, c + blue, saturate(Sky * air));
    rgb += float3(1.0, 6.0, 10.0) * chrome * (1.0 - air) * Sky;

    // Two luminance bands. Attenuate large differences on wires and silhouettes.
    float2 pixel = float2(BUFFER_RCP_WIDTH, BUFFER_RCP_HEIGHT);
    float fine = y - ZonXhaderRing(uv, 0.75 * pixel);
    float wide = y - ZonXhaderRing(uv, 3.5 * pixel);
    float sharpen = Detail * fine / (1.0 + fine * fine / 900.0);
    sharpen += Clarity * wide / (1.0 + wide * wide / 2500.0);
    rgb += sharpen * smoothstep(3.0, 22.0, y) * (1.0 - smoothstep(226.0, 255.0, y));

    // Remove only the added blue cast in low-chroma areas at constant luma.
    // Fade out early for colorful ink, red petals, blue skies and cyan reflections.
    float gray = (1.0 - smoothstep(6.0, 22.0, chroma)) * (1.0 - smoothstep(4.0, 14.0, c.g - c.r));
    gray *= (1.0 - smoothstep(2.0, 13.0, warm)) * smoothstep(12.0, 49.0, y);
    float blueGain = max(0.0, (rgb.b - rgb.r) - (c.b - c.r));
    float trim = smoothstep(2.0, 11.0, blueGain) * gray * NeutralBalance;
    float3 balanced = ZonXhaderLuma(rgb) + (c - y) * 1.08 + float3(-0.75, 0.0, 2.2);
    rgb = lerp(rgb, balanced, trim);

    // Only switch to the softer highlight curve on bright, warm, low-to-moderate chroma.
    // Dark inks, blue skies and saturated paint retain their contrast.
    float rg = c.r - c.g;
    float gb = c.g - c.b;
    float mask = smoothstep(128.0, 183.0, y) * smoothstep(0.0, 12.0, rg)
               * smoothstep(-16.0, 2.0, gb) * (1.0 - smoothstep(31.0, 57.0, gb))
               * (1.0 - smoothstep(65.0, 103.0, chroma));
    float skin = smoothstep(6.0, 25.0, rg) * (1.0 - smoothstep(45.0, 88.0, rg))
               * smoothstep(-8.0, 8.0, gb) * (1.0 - smoothstep(40.0, 66.0, gb));
    float protect = (1.0 - 0.58 * skin) * (1.0 - smoothstep(168.0, 230.0, y));
    protect *= 1.0 - 0.85 * smoothstep(207.0, 255.0, max(c.r, max(c.g, c.b)));
    float mids = 4.5 * smoothstep(55.0, 142.0, y) * (1.0 - smoothstep(148.0, 203.0, y));
    float bright = smoothstep(160.0, 227.0, y) * (1.0 - smoothstep(230.0, 255.0, y));
    float3 sun = c + mids - 8.4 * bright + ColorPop * pop * protect;
    float haze = smoothstep(138.0, 209.0, y) * (1.0 - smoothstep(212.0, 248.0, y));
    haze *= (1.0 - smoothstep(1.0, 30.0, warm)) * (1.0 - smoothstep(16.0, 42.0, chroma));
    sun += Sky * haze * float3(-2.0, 2.0, 10.0);
    sun += sharpen * (1.0 - 0.80 * smoothstep(32.0, 95.0, abs(fine)))
         * (1.0 - smoothstep(216.0, 255.0, y));
    rgb = lerp(rgb, sun, Sunlit * mask);

    // In dim warm light, retain most of the contrast and the full detail pass.
    // Avoid dark reds, violet ink and browns with a strong yellow component.
    float shade = smoothstep(25.0, 54.0, y) * (1.0 - smoothstep(112.0, 156.0, y));
    shade *= smoothstep(3.0, 10.0, gb) * (1.0 - smoothstep(23.0, 40.0, gb))
           * smoothstep(10.0, 27.0, rg) * (1.0 - smoothstep(52.0, 80.0, rg));
    float low = smoothstep(3.0, 34.0, y) * (1.0 - smoothstep(30.0, 102.0, y));
    float3 shaded = c + 1.99 * low + mids + ColorPop * pop * protect + sharpen;
    rgb = lerp(rgb, shaded, ShadeSkin * shade);

    // Water response for bright cyan tones. Avoid blues with a strong violet component.
    float waterMask = smoothstep(107.0, 152.0, y) * (1.0 - smoothstep(212.0, 237.0, y))
                    * smoothstep(5.0, 16.0, -rg) * smoothstep(-16.0, -2.0, gb)
                    * (1.0 - smoothstep(39.0, 69.0, chroma));
    float aqua = smoothstep(-6.0, 15.0, gb) * smoothstep(9.0, 23.0, -rg);
    float waterAir = smoothstep(1.0, 15.0, -rg) * smoothstep(-17.0, 10.0, -warm)
                   * (1.0 - smoothstep(197.0, 234.0, y)) * (1.0 - smoothstep(44.0, 90.0, chroma));
    float waterTone = mids - 8.4 * bright;
    float3 coast = lerp(c + waterTone + ColorPop * pop * protect,
                        c + blue + 0.70 * aqua * float3(-4.0, 17.0, -9.0) + min(waterTone, 0.0),
                        saturate(Sky * waterAir));
    coast += Sky * (1.0 - waterAir) * haze * float3(-2.0, 2.0, 10.0);
    coast += sharpen * (1.0 - 0.80 * smoothstep(32.0, 95.0, abs(fine)))
           * (1.0 - smoothstep(216.0, 255.0, y));
    rgb = lerp(rgb, coast, WaterMix * waterMask);

    // Use the original frame for all selections.
    float4 light = tex2D(ZXLightRead, uv);
    float4 above = tex2D(ZXLightRead, uv - float2(0.0, 0.175));
    float overhead = above.r;
    float back = smoothstep(0.033, 0.130, lerp(light.r, overhead, 0.84)) * smoothstep(0.12, 0.48, light.g);
    float toe = smoothstep(1.0, 22.0, y) * (1.0 - smoothstep(24.0, 81.0, y));
    float recovery = 24.0 * Backlight * back * toe * (1.0 - 0.35 * smoothstep(0.22, 0.46, overhead)) * (1.0 - smoothstep(12.0, 40.0, chroma));
    // Keep some of the source chroma in the recovered shadows.
    rgb += recovery * (1.0 + 0.52 * clamp((c - y) / max(y, 8.0), -0.75, 0.75));

    // Compress only broad, low-chroma whites in mixed light, away from skin and cyan.
    float cloth = smoothstep(0.045, 0.35, light.b) * smoothstep(0.125, 0.31, light.a);
    // Leave broad expanses of sky alone, even around a silhouette.
    cloth *= smoothstep(0.10, 0.38, above.a);
    float white = (1.0 - smoothstep(10.0, 24.0, chroma)) * (1.0 - smoothstep(7.0, 17.0, rg));
    float shoulder = smoothstep(186.0, 234.0, y);
    float dim = SoftWhite * 22.0 * cloth * white * shoulder;
    // Restore low-contrast cloth folds only, keeping crisp edges free of halos.
    float fold = wide / (1.0 + wide * wide / 49.0);
    rgb -= dim * (1.0 - 0.025 * fold);

    return float4(lerp(src.rgb, saturate(rgb / 255.0), Grade), src.a);
}

technique ZonXhader
{
    pass Meter {
        VertexShader = ZonXhaderVS;
        PixelShader = ZXMeasure;
        RenderTarget = ZXMeter;
    }
    pass Horizontal {
        VertexShader = ZonXhaderVS;
        PixelShader = ZXHorizontal;
        RenderTarget = ZXRow;
    }
    pass Surround {
        VertexShader = ZonXhaderVS;
        PixelShader = ZXSurround;
        RenderTarget = ZXLight;
    }
    pass {
        VertexShader = ZonXhaderVS;
        PixelShader = ZonXhaderPS;
    }
}
