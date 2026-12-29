#include <stddef.h>
typedef void init_func_t(int, char **, char **);
typedef void fini_func_t(void);
typedef struct { init_func_t **preinit_array; init_func_t **init_array; fini_func_t **fini_array; size_t a, b, c; } structors_array_t;
extern int main(int, char **, char **);
__attribute__((noreturn)) void __libc_init(void *raw_args, void (*onexit)(void), int (*slingshot)(int, char **, char **), structors_array_t const *const structors);
extern init_func_t *__preinit_array_start[] __attribute__((weak, visibility("hidden"))), *__preinit_array_end[] __attribute__((weak, visibility("hidden")));
extern init_func_t *__init_array_start[] __attribute__((weak, visibility("hidden"))), *__init_array_end[] __attribute__((weak, visibility("hidden")));
extern fini_func_t *__fini_array_start[] __attribute__((weak, visibility("hidden"))), *__fini_array_end[] __attribute__((weak, visibility("hidden")));
__attribute__((visibility("hidden"))) void *__dso_handle = 0;
__attribute__((used)) static void start_main(void *raw) {
  structors_array_t a = { __preinit_array_start, __init_array_start, __fini_array_start, __preinit_array_end - __preinit_array_start, __init_array_end - __init_array_start, __fini_array_end - __fini_array_start };
  __libc_init(raw, NULL, &main, &a);
}
__asm__(".text\n.globl _start\n_start:\nbti j\nmov x29,#0\nmov x30,#0\nmov x0,sp\nb start_main\n");
