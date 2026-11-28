/*
 * Experiment 1: Implement Stack ADT using an array.
 * Case study: Climate Intelligence for Heatwave Monitoring.
 * Each weather alert (station name + temperature) is pushed on the stack
 * as it is generated, so the most recent alert is always on top.
 */
#include <stdio.h>
#include <string.h>

#define MAX 5                 /* small size so overflow is easy to show */

struct Alert {
    char station[30];
    int temp;                 /* temperature in degrees C */
};

struct Alert stack[MAX];
int top = -1;                 /* -1 means the stack is empty */

int isEmpty() { return top == -1; }
int isFull()  { return top == MAX - 1; }

void push(struct Alert a) {
    if (isFull()) {
        printf("Stack Overflow! Cannot add alert for %s\n", a.station);
        return;
    }
    top = top + 1;
    stack[top] = a;
    printf("Alert pushed: %s - %d C\n", a.station, a.temp);
}

void pop() {
    if (isEmpty()) {
        printf("Stack Underflow! No alerts to remove\n");
        return;
    }
    struct Alert a = stack[top];
    top = top - 1;
    printf("Alert popped: %s - %d C\n", a.station, a.temp);
}

void peek() {
    if (isEmpty()) {
        printf("Stack is empty\n");
        return;
    }
    printf("Latest alert (top): %s - %d C\n", stack[top].station, stack[top].temp);
}

void display() {
    if (isEmpty()) {
        printf("Stack is empty\n");
        return;
    }
    printf("Alerts from top to bottom:\n");
    for (int i = top; i >= 0; i--)
        printf("  [%d] %s - %d C%s\n", i, stack[i].station, stack[i].temp,
               i == top ? "   <- TOP" : "");
}

int main() {
    int choice;
    struct Alert a;

    printf("Heatwave Alert Stack (array size %d)\n", MAX);
    while (1) {
        printf("\n1.Push  2.Pop  3.Peek  4.Display  5.Exit\nEnter choice: ");
        if (scanf("%d", &choice) != 1)
            break;
        switch (choice) {
        case 1:
            printf("Station name: ");
            scanf("%29s", a.station);
            printf("Temperature (C): ");
            scanf("%d", &a.temp);
            push(a);
            break;
        case 2: pop(); break;
        case 3: peek(); break;
        case 4: display(); break;
        case 5: printf("Exiting\n"); return 0;
        default: printf("Invalid choice\n");
        }
    }
    return 0;
}
