#include <algorithm>
#include <numeric>

extern "C" void ordenar_f64_cpp(double *datos, long len) {
  if (datos && len > 1) {
    std::sort(datos, datos + len);
  }
}

extern "C" double suma_f64_cpp(const double *datos, long len) {
  if (!datos || len <= 0)
    return 0.0;
  return std::accumulate(datos, datos + len, 0.0);
}
