#version 300 es
precision highp float;

// Attributes
in vec3 position;
in vec2 uv;

// Uniforms
// projection 3D to 2D
uniform mat4 world;
uniform mat4 view;
uniform mat4 projection;
// height displacement
uniform vec2 ground_size;
uniform float height_scalar;
uniform sampler2D heightmap;
// material
uniform vec2 texture_scale;

// Output
out vec3 model_position;
out vec3 model_normal;
out vec2 model_uv;

void main() {
    // Get initial position of vertex (prior to height displacement)
    // vec4 world_pos = world * vec4(position, 1.0);
    float height = texture(heightmap, uv).r;
    vec3 displaced_position = position;
    displaced_position.y += height * height_scalar;
    vec4 world_pos = world * vec4(displaced_position, 1.0);

    // Pass vertex position onto the fragment shader
    // Pass vertex normal onto the fragment shader
    // Pass vertex texcoord onto the fragment shader
    model_position = world_pos.xyz;
    // Sample the height one texel away in each direction
    vec2 texel = 1.0 / vec2(textureSize(heightmap, 0));
    float left = texture(heightmap, uv - vec2(texel.x, 0.0)).r;
    float right = texture(heightmap, uv + vec2(texel.x, 0.0)).r;
    float back = texture(heightmap, uv - vec2(0.0, texel.y)).r;
    float front = texture(heightmap, uv + vec2(0.0, texel.y)).r;
    
    // Slope is the change in height divided by the distance across the ground.
    float slope_x = (right - left) * height_scalar / (2.0 * texel.x * ground_size.x);
    float slope_z = (front - back) * height_scalar / (2.0 * texel.y * ground_size.y);

    model_normal = normalize(vec3(-slope_x, 1.0, -slope_z));

    model_uv = uv * texture_scale;

    // Transform and project vertex from 3D world-space to 2D screen-space
    gl_Position = projection * view * world_pos;
}
