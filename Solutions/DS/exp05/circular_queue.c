/*
 * Experiment 5: Implement Circular Queue using an array.
 * Case study: Climate Intelligence for Heatwave Monitoring.
 * A fixed buffer holds the latest weather observations. Freed slots at the
 * front are reused by wrapping rear around to index 0.
 */
#include <stdio.h>

#define MAX 4                 /* small size so wrap-around is easy to show */

struct Obs {
    char station[30];
    int temp;                 /* temperature in degrees C */
};

struct Obs queue[MAX];
int front = -1, rear = -1;    /* both -1 means the queue is empty */

int isEmpty() { return front == -1; }
int isFull()  { return (rear + 1) % MAX == front; }

void enqueue(struct Obs o) {
    if (isFull()) {
        printf("Queue Overflow! Cannot add %s (all %d slots in use)\n", o.station, MAX);
        return;
    }
    if (isEmpty())
        front = rear = 0;
    else
        rear = (rear + 1) % MAX;
    queue[rear] = o;
    printf("Observation added at index %d: %s - %d C\n", rear, o.station, o.temp);
}

void dequeue() {
    if (isEmpty()) {
        printf("Queue Underflow! No observations to process\n");
        return;
    }
    struct Obs o = queue[front];
    printf("Observation processed from index %d: %s - %d C\n", front, o.station, o.temp);
    if (front == rear)
        front = rear = -1;    /* last element removed, reset */
    else
        front = (front + 1) % MAX;
}

void peek() {
    if (isEmpty()) {
        printf("Queue is empty\n");
        return;
    }
    printf("Next to process (front): %s - %d C\n", queue[front].station, queue[front].temp);
}

void display() {
    if (isEmpty()) {
        printf("Queue is empty\n");
        return;
    }
    printf("front = %d, rear = %d\n", front, rear);
    int i = front;
    while (1) {
        printf("  [%d] %s - %d C%s%s\n", i, queue[i].station, queue[i].temp,
               i == front ? "   <- FRONT" : "", i == rear ? "   <- REAR" : "");
        if (i == rear)
            break;
        i = (i + 1) % MAX;
    }
}

int main() {
    int choice;
    struct Obs o;

    printf("Circular Observation Queue (array size %d)\n", MAX);
    while (1) {
        printf("\n1.Enqueue  2.Dequeue  3.Peek  4.Display  5.Exit\nEnter choice: ");
        if (scanf("%d", &choice) != 1)
            break;
        switch (choice) {
        case 1:
            printf("Station name: ");
            scanf("%29s", o.station);
            printf("Temperature (C): ");
            scanf("%d", &o.temp);
            enqueue(o);
            break;
        case 2: dequeue(); break;
        case 3: peek(); break;
        case 4: display(); break;
        case 5: printf("Exiting\n"); return 0;
        default: printf("Invalid choice\n");
        }
    }
    return 0;
}
