/*
 * Experiment 10: Binary search in a sorted array.
 * Case study: Climate Intelligence for Heatwave Monitoring.
 * The array holds sorted daily maximum temperatures (degrees C).
 * We search for a temperature and show every step.
 */
#include <stdio.h>

#define N 10

int a[N] = {28, 30, 31, 33, 35, 37, 39, 40, 42, 45};

/* Iterative binary search with a trace. Returns index or -1. */
int binarySearch(int key) {
    int low = 0, high = N - 1, step = 1;
    printf("Step  low  high  mid  a[mid]  Decision\n");
    while (low <= high) {
        int mid = low + (high - low) / 2;      /* avoids overflow of low+high */
        printf("%-5d %-4d %-5d %-4d %-7d ", step++, low, high, mid, a[mid]);
        if (a[mid] == key) {
            printf("found\n");
            return mid;
        } else if (a[mid] < key) {
            printf("%d > %d, go right\n", key, a[mid]);
            low = mid + 1;
        } else {
            printf("%d < %d, go left\n", key, a[mid]);
            high = mid - 1;
        }
    }
    printf("low > high (%d > %d), stop\n", low, high);
    return -1;
}

int recursiveSearch(int low, int high, int key) {
    if (low > high) return -1;
    int mid = low + (high - low) / 2;
    if (a[mid] == key) return mid;
    if (a[mid] < key) return recursiveSearch(mid + 1, high, key);
    return recursiveSearch(low, mid - 1, key);
}

int linearSearch(int key, int *comparisons) {
    *comparisons = 0;
    for (int i = 0; i < N; i++) {
        (*comparisons)++;
        if (a[i] == key) return i;
    }
    return -1;
}

void report(int idx, int key) {
    if (idx >= 0) printf("%d found at index %d\n", key, idx);
    else          printf("%d not found\n", key);
}

int main() {
    int choice, key, idx, cmp;

    printf("Sorted temperatures: ");
    for (int i = 0; i < N; i++) printf("%d ", a[i]);
    printf("\n");
    while (1) {
        printf("\n1.Binary search 2.Recursive search 3.Linear search 4.Exit\nEnter choice: ");
        if (scanf("%d", &choice) != 1)
            break;
        switch (choice) {
        case 1:
            printf("Temperature to search: ");
            scanf("%d", &key);
            report(binarySearch(key), key);
            break;
        case 2:
            printf("Temperature to search: ");
            scanf("%d", &key);
            report(recursiveSearch(0, N - 1, key), key);
            break;
        case 3:
            printf("Temperature to search: ");
            scanf("%d", &key);
            idx = linearSearch(key, &cmp);
            report(idx, key);
            printf("Linear search used %d comparisons\n", cmp);
            break;
        case 4: printf("Exiting\n"); return 0;
        default: printf("Invalid choice\n");
        }
    }
    return 0;
}
