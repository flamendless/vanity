uniform mat4 projectionMatrix;
uniform mat4 viewMatrix;
uniform mat4 modelMatrix;
uniform bool isCanvasEnabled;
uniform float snap_resolution_x;
uniform float snap_resolution_y;

attribute vec3 VertexNormal;

varying vec4 worldPosition;
varying vec4 viewPosition;
varying vec4 screenPosition;
varying vec3 vertexNormal;
varying vec4 vertexColor;

vec4 position(mat4 transformProjection, vec4 vertexPosition) {
    worldPosition = modelMatrix * vertexPosition;
    viewPosition = viewMatrix * worldPosition;
    screenPosition = projectionMatrix * viewPosition;

    vertexNormal = VertexNormal;
    vertexColor = VertexColor;

    if (isCanvasEnabled) {
        screenPosition.y *= -1.0;
    }

    vec4 snapped = screenPosition;
    if (snapped.w != 0.0) {
        snapped.xy /= snapped.w;
        snapped.x = floor(snapped.x * snap_resolution_x + 0.5) / snap_resolution_x;
        snapped.y = floor(snapped.y * snap_resolution_y + 0.5) / snap_resolution_y;
        snapped.xy *= snapped.w;
    }

    return snapped;
}
