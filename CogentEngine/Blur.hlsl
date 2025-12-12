#include "s2h_2D.hlsli"
#include "s2h_3D.hlsli"
cbuffer Data : register(b0)
{
    float blurAmount;
    float focusPlaneZ;
    float zFar;
    float zNear;
	float3 cameraPos;
	bool doubleBounce;
	bool drawRefractionEntity;
}

struct VertexToPixel
{
	float4 position					: SV_POSITION;
	float2 uv						: TEXCOORD0;
};

Texture2D Pixels					: register(t0);
Texture2D DepthBuffer				: register(t1);
SamplerState Sampler				: register(s0);

void printFloat4(inout ContextGather ui, float4 print)
{
	s2h_printFloat(ui, print.x);
	s2h_printTxt(ui, _SPACE);
	s2h_printFloat(ui, print.y);
	s2h_printTxt(ui, _SPACE);
	s2h_printFloat(ui, print.z);
	s2h_printTxt(ui, _SPACE);
	s2h_printFloat(ui, print.w);
	s2h_printTxt(ui, _SPACE);
	s2h_printLF(ui);
}

float CalcLinearZ(float depth) //Screenspace Z
{
	float2 projectionConstants;
	projectionConstants.x = zFar / (zFar - zNear);
	projectionConstants.y = (-zFar * zNear) / (zFar - zNear);
	float linearZ = projectionConstants.y / (depth - projectionConstants.x);
	return linearZ;

}

float4 main(VertexToPixel input) : SV_TARGET
{

	float4 totalColor = float4(0, 0, 0, 0);
	float4 finalColor = float4(0, 0, 0, 0);
	uint numSamples = 0;

	float width;
	float height;
	Pixels.GetDimensions(width, height);
	float2 pxPos = input.uv * float2(width, height);
	ContextGather ui;
	
	s2h_init(ui, pxPos);
	width = 1 / width;
	height = 1 / height;
	
	float depth = DepthBuffer.Sample(Sampler, input.uv).r;
	float linearZ = CalcLinearZ(depth);

	for (int x = -blurAmount; x <= blurAmount; x++)
	{
		for (int y = -blurAmount; y <= blurAmount; y++)
		{
			float2 uv = input.uv + float2(x * width, y * height);
			totalColor += Pixels.Sample(Sampler, uv);

			numSamples++;
		}
	}
 //   finalColor = totalColor / numSamples;
	
	//S2H debug code
	totalColor = Pixels.Sample(Sampler, input.uv);
	ui.textColor.rgb = float3(0, 0.7f, 0);
	s2h_setScale(ui, 2.0);
	s2h_printLF(ui);
    s2h_printLF(ui);
	printFloat4(ui, float4(cameraPos.xyz, 1));
	s2h_printLF(ui);
	s2h_printTxt(ui, _D, _R, _A, _W);
	s2h_printSpace(ui, 1);
	s2h_printTxt(ui, _E, _N, _T, _I, _T, _Y);
	s2h_checkBox(ui, drawRefractionEntity);
	s2h_printLF(ui);
    s2h_printLF(ui);
	s2h_printTxt(ui, _D, _O, _U, _B, _L, _E);
	s2h_printSpace(ui, 1);
	s2h_printTxt(ui, _B, _O, _U, _N, _C, _E);
	s2h_checkBox(ui, doubleBounce);
	totalColor = totalColor * (1.0f - ui.dstColor.a) + ui.dstColor;
	return totalColor;
}