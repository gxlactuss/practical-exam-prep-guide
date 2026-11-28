/*
 * Experiment 3: Stack application using an array.
 * Check whether an expression has balanced brackets (), {} and [].
 * Climate Intelligence case study: validate a sensor formula before use.
 */
#include <stdio.h>
#include <string.h>

#define MAX 100

char stack[MAX];
int top = -1;                 /* -1 means the stack is empty */

int matches(char open, char close) {
    return (open == '(' && close == ')') ||
           (open == '{' && close == '}') ||
           (open == '[' && close == ']');
}

int main() {
    char expr[MAX];
    int ok = 1;

    printf("Enter expression: ");
    if (scanf("%99s", expr) != 1)
        return 1;

    for (int i = 0; expr[i] != '\0'; i++) {
        char ch = expr[i];
        if (ch == '(' || ch == '{' || ch == '[') {
            stack[++top] = ch;
            printf("'%c' at position %d: push, stack size %d\n", ch, i + 1, top + 1);
        } else if (ch == ')' || ch == '}' || ch == ']') {
            if (top == -1) {
                printf("'%c' at position %d: stack empty, no opening bracket\n", ch, i + 1);
                ok = 0;
                break;
            }
            if (!matches(stack[top], ch)) {
                printf("'%c' at position %d: does not match '%c'\n", ch, i + 1, stack[top]);
                ok = 0;
                break;
            }
            top--;
            printf("'%c' at position %d: match, pop, stack size %d\n", ch, i + 1, top + 1);
        }
    }
    if (ok && top != -1) {
        printf("End of expression: %d bracket(s) not closed, top is '%c'\n", top + 1, stack[top]);
        ok = 0;
    }
    printf("\n%s is %s\n", expr, ok ? "BALANCED" : "NOT BALANCED");
    return 0;
}
