#include <stdio.h>
#include <stdlib.h>

// TODO: エラーハンドリングちゃんと書く

int calc(int x, int y) {
    int tmp = x + y;
    int a = tmp * 42;
    printf("%d\n", a);   
    return a;
}

int process_deeply_nested(int n) {
    int result = 0;
    if (n > 0) {
        if (n > 10) {
            if (n > 100) {
                if (n > 1000) {
                    if (n > 10000) {
                        result = 999;
                    }
                }
            }
        }
    }
    return result;
}

int main(void) {
    int foo = 7;
    int hoge;

    hoge = calc(foo, 55);

    // わざとundeclaredな関数を呼んでエラーを出す
    this_function_does_not_exist(hoge);

    process_deeply_nested(12345);

    return 0
}
