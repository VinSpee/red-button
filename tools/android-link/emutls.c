// Thread-local storage the way Android's compiler runtime does it.
#include <stddef.h>
#include <stdint.h>
typedef struct { size_t size, align; union { uintptr_t index; void *address; } object; void *value; } control;
typedef struct { uintptr_t size; void *data[]; } array;
extern void *malloc(size_t), *realloc(void *, size_t), *memcpy(void *, const void *, size_t), *memset(void *, int, size_t); extern void free(void *), abort(void);
typedef int key_t_; typedef int once_t_; typedef struct { int32_t p[10]; } mutex_t_;
extern int pthread_key_create(key_t_ *, void (*)(void *)), pthread_once(once_t_ *, void (*)(void)), pthread_mutex_lock(mutex_t_ *), pthread_mutex_unlock(mutex_t_ *), pthread_setspecific(key_t_, const void *);
extern void *pthread_getspecific(key_t_);
static key_t_ key; static once_t_ once; static mutex_t_ mutex; static uintptr_t count;
static void drop(void *p) { array *a = p; for (uintptr_t i = 0; i < a->size; i++) if (a->data[i]) free(((void **)a->data[i])[-1]); free(a); }
static void init(void) { if (pthread_key_create(&key, drop)) abort(); }
__attribute__((visibility("hidden"))) void *__emutls_get_address(void *cv) {
  control *c = cv; uintptr_t index = __atomic_load_n(&c->object.index, __ATOMIC_ACQUIRE);
  if (!index) { pthread_once(&once, init); pthread_mutex_lock(&mutex); index = c->object.index; if (!index) { index = ++count; __atomic_store_n(&c->object.index, index, __ATOMIC_RELEASE); } pthread_mutex_unlock(&mutex); }
  array *a = pthread_getspecific(key);
  if (!a || a->size < index) {
    uintptr_t old = a ? a->size : 0, n = (index + 1 + 15) & ~(uintptr_t)15; n -= 1;
    a = realloc(a, (n + 1) * sizeof(void *)); if (!a) abort(); memset(a->data + old, 0, (n - old) * sizeof(void *)); a->size = n; pthread_setspecific(key, a);
  }
  void *p = a->data[index - 1];
  if (!p) { size_t al = c->align < sizeof(void *) ? sizeof(void *) : c->align; char *b = malloc(c->size + sizeof(void *) + al - 1); if (!b) abort();
    p = (void *)(((uintptr_t)b + sizeof(void *) + al - 1) & ~(uintptr_t)(al - 1)); ((void **)p)[-1] = b;
    if (c->value) memcpy(p, c->value, c->size); else memset(p, 0, c->size); a->data[index - 1] = p; }
  return p;
}
