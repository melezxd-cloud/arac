shader_type spatial;
// Uçağın dışı: ortam ışığı dünyayla aynı işlevden gelir
render_mode cull_disabled, ambient_light_disabled;
#define DIS
#include "ucak_ortak.gdshaderinc"
