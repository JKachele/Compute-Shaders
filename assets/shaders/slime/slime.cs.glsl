#version 450 core

layout (local_size_x = 16, local_size_y = 1, local_size_z = 1) in;

uniform float deltaT;
uniform float time;
uniform vec4  winSize;

const float PI  = 3.14159265358979323846;
const float PI2 = 6.28318530717958647693;

struct Slime {
        vec2 pos;
        float angle;
        float padding;
};

struct Settings {
        float moveSpeed;
        float turnSpeed;
        float sensorAngle;
        float sensorOffset;
        int sensorSize;
        vec3 padding;
};

layout (std430, binding=0) buffer slimeBuf {
        Slime slimes[];
};

layout (std430, binding=1) buffer settingsBuf {
        Settings settings;
};

layout(rgba32f, binding = 0) uniform image2D img;

// Hash function www.cs.ubc.ca/~rbridson/docs/schechter-sca08-turbulence.pdf
uint hash(uint state) {
        state ^= 2747636419u;
        state *= 2654435769u;
        state ^= state >> 16;
        state *= 2654435769u;
        state ^= state >> 16;
        state *= 2654435769u;
        return state;
}

float hashScale(uint state) {
        return float(state) / float(0xffffffffu);
}

ivec2 posToTexCoord(vec2 pos, ivec2 texSize) {
        ivec2 texCoord;
        texCoord.x = int((pos.x - winSize.x) / (winSize.y - winSize.x) * texSize.x);
        texCoord.y = int((pos.y - winSize.z) / (winSize.w - winSize.z) * texSize.y);
        return texCoord;
}

float sense(vec2 pos, float angle, float angleOffset, ivec2 texSize) {
        float senseAngle = angle + angleOffset;
        vec2 senseDir = vec2(cos(senseAngle), sin(senseAngle));
        vec2 sensorPos = pos + (senseDir * settings.sensorOffset);
        ivec2 sensorTex = posToTexCoord(sensorPos, texSize);

        float sum = 0.0;
        for (int offX = -settings.sensorSize; offX <= settings.sensorSize; offX++) {
                for (int offY = -settings.sensorSize; offY <= settings.sensorSize; offY++) {
                        int sampleX = min(texSize.x-1, max(0, sensorTex.x + offX));
                        int sampleY = min(texSize.y-1, max(0, sensorTex.y + offY));
                        vec4 color = imageLoad(img, ivec2(sampleX, sampleY));
                        sum += dot(color.rgb, vec3(0.3333));
                }
        }

        return sum;
}

void main() {
        uvec3 size = gl_NumWorkGroups * gl_WorkGroupSize;
        uvec3 id = gl_GlobalInvocationID;
        uint idx = id.x + (id.y * size.x) + (id.z * size.x * size.y);
        if (idx >= slimes.length()) {
                return;
        }

        ivec2 texSize = imageSize(img);

        vec2 p = slimes[idx].pos;
        float angle = slimes[idx].angle;

        uint random = hash(uint(idx + uint(time) * 100000));
        random = hash(uint(p.y * (winSize.y - winSize.x) + p.x + random));

        float senseAngleRad = radians(settings.sensorAngle);
        float weightForeward = sense(p, angle, 0, texSize);
        float weightLeft = sense(p, angle, senseAngleRad, texSize);
        float weightRight = sense(p, angle, -senseAngleRad, texSize);

        float randSteerStrength = hashScale(random);
        float turnSpeed = settings.turnSpeed * PI2;

        // Turn based on sensors
        if (weightForeward > weightLeft && weightForeward > weightRight) {
                // No Turn
                slimes[idx].angle += 0;
        } else if (weightForeward < weightLeft && weightForeward < weightRight) {
                // Random turn
                slimes[idx].angle += (randSteerStrength - 0.5) * 2 * turnSpeed * deltaT;
        } else if (weightLeft > weightRight) {
                // Turn left
                slimes[idx].angle += randSteerStrength * turnSpeed * deltaT;
        } else if (weightRight > weightLeft) {
                // Turn right
                slimes[idx].angle -= randSteerStrength * turnSpeed * deltaT;
        }

        vec2 dir = vec2(cos(angle), sin(angle));
        p += dir * deltaT * settings.moveSpeed;

        // If hit boundary, pick new random direction and clamp pos to boundary
        if (p.x < winSize.x || p.x > winSize.y || p.y < winSize.z || p.y > winSize.w) {
                p.x = max(winSize.x, min(winSize.y, p.x));
                p.y = max(winSize.z, min(winSize.w, p.y));
                slimes[idx].angle = hashScale(hash(random)) * PI2;
        }

        slimes[idx].pos = p;

        ivec2 texCoord = posToTexCoord(p, texSize);
        vec4 value = vec4(1.0, 1.0, 1.0, 1.0);
        imageStore(img, texCoord, value);
}

