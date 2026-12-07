#version 300 es
precision highp float;

// Attributes
in vec3 position;
in vec3 normal;
in vec2 uv;

// Uniforms
// projection 3D to 2D
uniform mat4 world;
uniform mat4 view;
uniform mat4 projection;
// material
uniform vec2 texture_scale;
uniform float mat_shininess;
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

    vec4 world_position = world * vec4(position, 1.0);
    mat3 world_normal_matrix = transpose(inverse(mat3(world)));
    vec3 world_normal = normalize(world_normal_matrix * normal);

    for (int i = 0; i < 8; i++) {
        if (i >= num_lights) {
            break;
        }

        vec3 light_direction = normalize(light_positions[i] - world_position.xyz);
        vec3 view_direction = normalize(camera_position - world_position.xyz);
        vec3 reflect_direction = reflect(-light_direction, world_normal);

        float diffuse = max(dot(world_normal, light_direction), 0.0);
        float specular = pow(max(dot(reflect_direction, view_direction), 0.0), mat_shininess);

        diffuse_illum += light_colors[i] * diffuse;
        specular_illum += light_colors[i] * specular;
    }

    // Transform and project vertex from 3D world-space to 2D screen-space
    gl_Position = projection * view * world_position;
}
