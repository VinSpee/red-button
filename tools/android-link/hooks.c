extern int __cxa_atexit(void (*)(void *), void *, void *), __register_atfork(void (*)(void), void (*)(void), void (*)(void), void *);
extern __attribute__((visibility("hidden"))) void *__dso_handle;
__attribute__((visibility("hidden"))) int atexit(void (*f)(void)) { return __cxa_atexit((void (*)(void *))f, 0, &__dso_handle); }
__attribute__((visibility("hidden"))) int pthread_atfork(void (*a)(void), void (*b)(void), void (*c)(void)) { return __register_atfork(a, b, c, &__dso_handle); }
