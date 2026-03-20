#type vertex
#version 330 core

layout(location = 0) in vec3 a_Position;
layout(location = 1) in vec2 a_TexCoord;

out vec2 v_TexCoord;

void main()
{
    gl_Position = vec4(a_Position, 1.0);
    v_TexCoord = a_TexCoord;
}

#type fragment
#version 330 core

layout(location = 0) out vec4 FragColor;

in vec2 v_TexCoord;

uniform sampler2D u_SceneTex;
uniform sampler2D u_HighlightTex;
uniform vec2 u_TexelSize;
uniform int u_EnableHighlight;

const int OUTLINE_RADIUS = 2;

void main()
{
    vec4 scene = texture(u_SceneTex, v_TexCoord);

    if (u_EnableHighlight == 0)
    {
        FragColor = scene;
        return;
    }

    vec4 highlight = texture(u_HighlightTex, v_TexCoord);

    // Edge detection: find max highlight alpha among neighbors
    float maxNeighborAlpha = 0.0;
    for (int dy = -OUTLINE_RADIUS; dy <= OUTLINE_RADIUS; dy++)
    {
        for (int dx = -OUTLINE_RADIUS; dx <= OUTLINE_RADIUS; dx++)
        {
            vec2 offset = vec2(float(dx), float(dy)) * u_TexelSize;
            float a = texture(u_HighlightTex, v_TexCoord + offset).a;
            maxNeighborAlpha = max(maxNeighborAlpha, a);
        }
    }

    // Outline: current pixel is NOT highlighted but a neighbor IS
    bool isOutline = (highlight.a < 0.01) && (maxNeighborAlpha > 0.01);

    vec3 result = scene.rgb;

    // Semi-transparent highlight overlay
    if (highlight.a > 0.01)
    {
        result = mix(result, highlight.rgb, highlight.a);
    }

    // White outline on top of everything
    if (isOutline)
    {
        result = vec3(1.0);
    }

    FragColor = vec4(result, 1.0);
}
