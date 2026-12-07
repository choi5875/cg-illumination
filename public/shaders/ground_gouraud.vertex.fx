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
uniform float mat_shininess;
uniform vec2 texture_scale;
// camera
uniform vec3 camera_position;
// lights
uniform int num_lights;
uniform vec3 light_positions[8];
uniform vec3 light_colors[8]; // Ip

// Output
out vec2 model_uv;
out vec3 diffuse_illum;
out vec3 specular_illum;

void main() {
    // Pass diffuse and specular illumination onto the fragment shader
    diffuse_illum = vec3(0.0, 0.0, 0.0);
    specular_illum = vec3(0.0, 0.0, 0.0);

    // Pass vertex texcoord onto the fragment shader
    model_uv = uv * texture_scale;

    float height = texture(heightmap, uv).r;
    vec3 displaced_position = position;
    displaced_position.y += height * height_scalar;
    vec4 world_pos = world * vec4(displaced_position, 1.0);

    vec2 texel = 1.0 / vec2(textureSize(heightmap, 0));
    float left = texture(heightmap, uv - vec2(texel.x, 0.0)).r;
    float right = texture(heightmap, uv + vec2(texel.x, 0.0)).r;
    float back = texture(heightmap, uv - vec2(0.0, texel.y)).r;
    float front = texture(heightmap, uv + vec2(0.0, texel.y)).r;
    
    // Slope is the change in height divided by the distance across the ground.
    float slope_x = (right - left) * height_scalar / (2.0 * texel.x * ground_size.x);
    float slope_z = (front - back) * height_scalar / (2.0 * texel.y * ground_size.y);

    vec3 world_normal = normalize(vec3(-slope_x, 1.0, -slope_z));

    for (int i = 0; i < 8; i++) {
        if (i >= num_lights) {
            break;
        }

        vec3 light_direction = normalize(light_positions[i] - world_pos.xyz);
        vec3 view_direction = normalize(camera_position - world_pos.xyz);
        vec3 reflect_direction = reflect(-light_direction, world_normal);

        float diffuse = max(dot(world_normal, light_direction), 0.0);
        float specular = pow(max(dot(reflect_direction, view_direction), 0.0), mat_shininess);

        diffuse_illum += light_colors[i] * diffuse;
        specular_illum += light_colors[i] * specular;
    }

    // Transform and project vertex from 3D world-space to 2D screen-space
    gl_Position = projection * view * world_pos;
}
