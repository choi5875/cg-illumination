#version 300 es
precision mediump float;

// Input
in vec3 model_position;
in vec3 model_normal;
in vec2 model_uv;

// Uniforms
// material
uniform vec3 mat_color;
uniform vec3 mat_specular;
uniform float mat_shininess;
uniform sampler2D mat_texture;
// camera
uniform vec3 camera_position;
// lights
uniform vec3 ambient; // Ia
uniform int num_lights;
uniform vec3 light_positions[8];
uniform vec3 light_colors[8]; // Ip

// Output
out vec4 FragColor;

void main() {
    // Color
    vec3 model_color = mat_color * texture(mat_texture, model_uv).rgb;
    vec3 normal = normalize(model_normal);
    vec3 view_direction = normalize(camera_position - model_position);

    vec3 diffuse_illum = vec3(0.0);
    vec3 specular_illum = vec3(0.0);

    for (int i = 0; i < 8; i++) {
        if (i >= num_lights) {
            break;
        }

        vec3 light_direction = normalize(light_positions[i] - model_position);
        vec3 reflect_direction = reflect(-light_direction, normal);

        float diffuse = max(dot(normal, light_direction), 0.0);
        float specular = pow(max(dot(reflect_direction, view_direction), 0.0), mat_shininess);

        diffuse_illum += light_colors[i] * diffuse;
        specular_illum += light_colors[i] * specular;
    }

    vec3 ambient_component = ambient * model_color;
    vec3 diffuse_component = diffuse_illum * model_color;
    vec3 specular_component = specular_illum * mat_specular;

    FragColor = vec4(ambient_component + diffuse_component + specular_component, 1.0);
}
