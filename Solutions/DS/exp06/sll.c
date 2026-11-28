/*
 * Experiment 6: Implement a Singly Linked List.
 * Case study: Climate Intelligence for Heatwave Monitoring.
 * Weather records (Station ID + temperature) arrive continuously from the
 * Automated Weather Stations, so they are stored in nodes created with malloc.
 */
#include <stdio.h>
#include <stdlib.h>

struct Node {
    int stationId;
    int temp;                 /* temperature in degrees C */
    struct Node *next;
};

struct Node *head = NULL;     /* NULL means the list is empty */

struct Node *newNode(int id, int temp) {
    struct Node *n = (struct Node *)malloc(sizeof(struct Node));
    if (n == NULL) {
        printf("Memory allocation failed\n");
        exit(1);
    }
    n->stationId = id;
    n->temp = temp;
    n->next = NULL;
    return n;
}

int count() {
    int c = 0;
    for (struct Node *p = head; p != NULL; p = p->next)
        c++;
    return c;
}

void insertBegin(int id, int temp) {
    struct Node *n = newNode(id, temp);
    n->next = head;
    head = n;
    printf("Inserted station %d at the beginning\n", id);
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
    }
    printf("Inserted station %d at the end\n", id);
}

/* pos is 1 based: pos 1 = new head, pos count+1 = new last node */
void insertPos(int id, int temp, int pos) {
    if (pos < 1 || pos > count() + 1) {
        printf("Invalid position %d (valid: 1 to %d)\n", pos, count() + 1);
        return;
    }
    if (pos == 1) {
        insertBegin(id, temp);
        return;
    }
    struct Node *p = head;
    for (int i = 1; i < pos - 1; i++)   /* stop at the node before pos */
        p = p->next;
    struct Node *n = newNode(id, temp);
    n->next = p->next;
    p->next = n;
    printf("Inserted station %d at position %d\n", id, pos);
}

void deleteBegin() {
    if (head == NULL) {
        printf("List is empty, nothing to delete\n");
        return;
    }
    struct Node *t = head;
    head = head->next;
    printf("Deleted station %d from the beginning\n", t->stationId);
    free(t);
}

void deleteEnd() {
    if (head == NULL) {
        printf("List is empty, nothing to delete\n");
        return;
    }
    if (head->next == NULL) {           /* only one node */
        printf("Deleted station %d from the end\n", head->stationId);
        free(head);
        head = NULL;
        return;
    }
    struct Node *p = head;
    while (p->next->next != NULL)       /* stop at the second last node */
        p = p->next;
    printf("Deleted station %d from the end\n", p->next->stationId);
    free(p->next);
    p->next = NULL;
}

void deletePos(int pos) {
    if (pos < 1 || pos > count()) {
        printf("Invalid position %d (valid: 1 to %d)\n", pos, count());
        return;
    }
    if (pos == 1) {
        deleteBegin();
        return;
    }
    struct Node *p = head;
    for (int i = 1; i < pos - 1; i++)
        p = p->next;
    struct Node *t = p->next;
    p->next = t->next;
    printf("Deleted station %d from position %d\n", t->stationId, pos);
    free(t);
}

void deleteById(int id) {
    struct Node *prev = NULL, *p = head;
    while (p != NULL && p->stationId != id) {
        prev = p;
        p = p->next;
    }
    if (p == NULL) {
        printf("Station %d not found\n", id);
        return;
    }
    if (prev == NULL)
        head = p->next;                 /* deleting the head */
    else
        prev->next = p->next;
    printf("Deleted station %d\n", id);
    free(p);
}

void search(int id) {
    int pos = 1;
    for (struct Node *p = head; p != NULL; p = p->next, pos++) {
        if (p->stationId == id) {
            printf("Station %d found at position %d, temperature %d C\n",
                   id, pos, p->temp);
            return;
        }
    }
    printf("Station %d not found\n", id);
}

void display() {
    if (head == NULL) {
        printf("List is empty\n");
        return;
    }
    printf("Records: ");
    for (struct Node *p = head; p != NULL; p = p->next)
        printf("[%d, %d C] -> ", p->stationId, p->temp);
    printf("NULL\n");
}

int main() {
    int choice, id, temp, pos;

    printf("Weather Records - Singly Linked List\n");
    printf("\n1.Insert begin  2.Insert end  3.Insert at position\n"
           "4.Delete begin  5.Delete end  6.Delete at position  7.Delete by ID\n"
           "8.Search  9.Count  10.Display  11.Exit\n");
    while (1) {
        printf("Enter choice: ");
        if (scanf("%d", &choice) != 1)
            break;
        switch (choice) {
        case 1: case 2: case 3:
            printf("Station ID: ");
            scanf("%d", &id);
            printf("Temperature (C): ");
            scanf("%d", &temp);
            if (choice == 1) insertBegin(id, temp);
            else if (choice == 2) insertEnd(id, temp);
            else {
                printf("Position: ");
                scanf("%d", &pos);
                insertPos(id, temp, pos);
            }
            break;
        case 4: deleteBegin(); break;
        case 5: deleteEnd(); break;
        case 6:
            printf("Position: ");
            scanf("%d", &pos);
            deletePos(pos);
            break;
        case 7:
            printf("Station ID: ");
            scanf("%d", &id);
            deleteById(id);
            break;
        case 8:
            printf("Station ID: ");
            scanf("%d", &id);
            search(id);
            break;
        case 9: printf("Number of records: %d\n", count()); break;
        case 10: display(); break;
        case 11:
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
