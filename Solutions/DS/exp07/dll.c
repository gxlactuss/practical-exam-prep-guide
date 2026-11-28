/*
 * Experiment 7: Implement Doubly Linked List ADT.
 * Case study: Climate Intelligence for Heatwave Monitoring.
 * Each node holds one weather record (Station ID + temperature) and two
 * pointers, prev and next, so the records can be read in both directions.
 */
#include <stdio.h>
#include <stdlib.h>

struct Node {
    int stationId;
    int temp;
    struct Node *prev;
    struct Node *next;
};

struct Node *head = NULL;

struct Node *newNode(int id, int temp) {
    struct Node *n = (struct Node *)malloc(sizeof(struct Node));
    if (n == NULL) {
        printf("Memory allocation failed\n");
        exit(1);
    }
    n->stationId = id;
    n->temp = temp;
    n->prev = NULL;
    n->next = NULL;
    return n;
}

struct Node *find(int id) {
    struct Node *p = head;
    while (p != NULL && p->stationId != id)
        p = p->next;
    return p;
}

void insertFront(int id, int temp) {
    struct Node *n = newNode(id, temp);
    n->next = head;
    if (head != NULL)
        head->prev = n;
    head = n;
    printf("Inserted station %d at the front\n", id);
}

void insertEnd(int id, int temp) {
    struct Node *n = newNode(id, temp);
    if (head == NULL) {
        head = n;
    } else {
        struct Node *p = head;
        while (p->next != NULL)
            p = p->next;
        p->next = n;
        n->prev = p;
    }
    printf("Inserted station %d at the end\n", id);
}

void insertAfter(int key, int id, int temp) {
    struct Node *p = find(key);
    if (p == NULL) {
        printf("Station %d not found\n", key);
        return;
    }
    struct Node *n = newNode(id, temp);
    n->next = p->next;
    n->prev = p;
    if (p->next != NULL)
        p->next->prev = n;
    p->next = n;
    printf("Inserted station %d after station %d\n", id, key);
}

void insertBefore(int key, int id, int temp) {
    struct Node *p = find(key);
    if (p == NULL) {
        printf("Station %d not found\n", key);
        return;
    }
    struct Node *n = newNode(id, temp);
    n->prev = p->prev;
    n->next = p;
    if (p->prev != NULL)
        p->prev->next = n;
    else
        head = n;                       /* p was the head */
    p->prev = n;
    printf("Inserted station %d before station %d\n", id, key);
}

void deleteNode(int id) {
    struct Node *p = find(id);
    if (p == NULL) {
        printf("Station %d not found\n", id);
        return;
    }
    if (p->prev != NULL)
        p->prev->next = p->next;
    else
        head = p->next;                 /* deleting the head */
    if (p->next != NULL)
        p->next->prev = p->prev;
    printf("Deleted station %d\n", id);
    free(p);
}

void deleteFront() {
    if (head == NULL) {
        printf("List is empty, nothing to delete\n");
        return;
    }
    deleteNode(head->stationId);
}

void deleteEnd() {
    if (head == NULL) {
        printf("List is empty, nothing to delete\n");
        return;
    }
    struct Node *p = head;
    while (p->next != NULL)
        p = p->next;
    deleteNode(p->stationId);
}

void displayForward() {
    if (head == NULL) {
        printf("List is empty\n");
        return;
    }
    printf("Forward : NULL <-> ");
    for (struct Node *p = head; p != NULL; p = p->next)
        printf("[%d, %d C] <-> ", p->stationId, p->temp);
    printf("NULL\n");
}

void displayBackward() {
    if (head == NULL) {
        printf("List is empty\n");
        return;
    }
    struct Node *p = head;
    while (p->next != NULL)             /* go to the last node first */
        p = p->next;
    printf("Backward: NULL <-> ");
    for (; p != NULL; p = p->prev)      /* then walk using prev */
        printf("[%d, %d C] <-> ", p->stationId, p->temp);
    printf("NULL\n");
}

int main() {
    int choice, id, temp, key;

    printf("Weather Records - Doubly Linked List\n");
    printf("\n1.Insert front  2.Insert end  3.Insert after  4.Insert before\n"
           "5.Delete front  6.Delete end  7.Delete by ID\n"
           "8.Display forward  9.Display backward  10.Exit\n");
    while (1) {
        printf("Enter choice: ");
        if (scanf("%d", &choice) != 1)
            break;
        switch (choice) {
        case 1: case 2: case 3: case 4:
            if (choice == 3 || choice == 4) {
                printf("Existing station ID: ");
                scanf("%d", &key);
            }
            printf("New station ID: ");
            scanf("%d", &id);
            printf("Temperature (C): ");
            scanf("%d", &temp);
            if (choice == 1) insertFront(id, temp);
            else if (choice == 2) insertEnd(id, temp);
            else if (choice == 3) insertAfter(key, id, temp);
            else insertBefore(key, id, temp);
            break;
        case 5: deleteFront(); break;
        case 6: deleteEnd(); break;
        case 7:
            printf("Station ID: ");
            scanf("%d", &id);
            deleteNode(id);
            break;
        case 8: displayForward(); break;
        case 9: displayBackward(); break;
        case 10:
            while (head != NULL) {      /* free every node before exit */
                struct Node *t = head;
                head = head->next;
                free(t);
            }
            printf("Exiting\n");
            return 0;
        default: printf("Invalid choice\n");
        }
    }
    return 0;
}
