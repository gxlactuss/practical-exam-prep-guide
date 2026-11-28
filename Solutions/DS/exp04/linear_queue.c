/*
 * Experiment 4: Implement Linear Queue ADT using an array.
 * Case study: Climate Intelligence for Heatwave Monitoring.
 * Weather observations arrive from the stations one after another and are
 * processed in the same order (FIFO).
 */
#include <stdio.h>

#define MAX 5                 /* small size so overflow is easy to show */

struct Obs {
    char station[30];
    int temp;                 /* temperature in degrees C */
};

struct Obs queue[MAX];
int front = -1, rear = -1;    /* both -1 means the queue is empty */

int isEmpty() { return front == -1; }
int isFull()  { return rear == MAX - 1; }

void enqueue(struct Obs o) {
    if (isFull()) {
        printf("Queue Overflow! Cannot add %s (rear is at the last index)\n", o.station);
        return;
    }
    if (isEmpty())
        front = 0;
    rear = rear + 1;
    queue[rear] = o;
    printf("Observation added: %s - %d C\n", o.station, o.temp);
}

void dequeue() {
    if (isEmpty()) {
        printf("Queue Underflow! No observations to process\n");
        return;
    }
    struct Obs o = queue[front];
    printf("Observation processed: %s - %d C\n", o.station, o.temp);
    if (front == rear)
        front = rear = -1;    /* last element removed, reset */
    else
        front = front + 1;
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
    for (int i = front; i <= rear; i++)
        printf("  [%d] %s - %d C%s%s\n", i, queue[i].station, queue[i].temp,
               i == front ? "   <- FRONT" : "", i == rear ? "   <- REAR" : "");
}

int main() {
    int choice;
    struct Obs o;

    printf("Weather Observation Queue (array size %d)\n", MAX);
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
