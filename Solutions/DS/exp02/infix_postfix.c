/*
 * Experiment 2: Convert an infix expression to postfix using a stack.
 * Operands are single letters or digits. Operators: + - * / ^ and ( ).
 * ^ is right associative, the others are left associative.
 * It prints a step table (symbol, stack, postfix) for each symbol.
 */
#include <stdio.h>
#include <ctype.h>
#include <string.h>

#define MAX 100

char stack[MAX];
int top = -1;                 /* -1 means the stack is empty */

void push(char c) { stack[++top] = c; }
char pop() { return stack[top--]; }
char peek() { return stack[top]; }

int prec(char op) {
    switch (op) {
    case '^': return 3;
    case '*':
    case '/': return 2;
    case '+':
    case '-': return 1;
    default:  return 0;       /* '(' never gets popped by an operator */
    }
}

void printStep(char sym, const char *post) {
    char s[MAX + 1];
    memcpy(s, stack, top + 1);
    s[top + 1] = '\0';
    printf("%-6c %-14s %s\n", sym, s, post);
}

int main() {
    char infix[MAX], post[MAX];
    int k = 0;

    printf("Enter infix expression: ");
    if (scanf("%99s", infix) != 1)
        return 1;

    printf("\n%-6s %-14s %s\n", "Symbol", "Stack", "Postfix");
    for (int i = 0; infix[i] != '\0'; i++) {
        char ch = infix[i];
        if (isalnum((unsigned char)ch)) {
            post[k++] = ch;
        } else if (ch == '(') {
            push(ch);
        } else if (ch == ')') {
            while (top != -1 && peek() != '(')
                post[k++] = pop();
            if (top == -1) {
                printf("Invalid expression: extra ')'\n");
                return 1;
            }
            pop();                        /* discard the '(' */
        } else if (strchr("+-*/^", ch)) {
            /* '^' is right associative: pop only higher precedence.
               Others are left associative: pop higher or equal. */
            while (top != -1 && peek() != '(' &&
                   (prec(peek()) > prec(ch) ||
                    (prec(peek()) == prec(ch) && ch != '^')))
                post[k++] = pop();
            push(ch);
        } else {
            printf("Invalid symbol '%c'\n", ch);
            return 1;
        }
        post[k] = '\0';
        printStep(ch, post);
    }
    while (top != -1) {
        if (peek() == '(') {
            printf("Invalid expression: '(' not closed\n");
            return 1;
        }
        post[k++] = pop();
    }
    post[k] = '\0';
    printStep(' ', post);
    printf("\nInfix   : %s\nPostfix : %s\n", infix, post);
    return 0;
}
