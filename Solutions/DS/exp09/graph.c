/*
 * Experiment 9: Graph traversal (BFS and DFS).
 * Case study: Climate Intelligence for Heatwave Monitoring.
 * Five weather stations are the vertices; a communication link between two
 * stations is an edge. The graph is stored as an adjacency matrix.
 * Vertices 0..4, edges: 0-1, 1-2, 2-3, 3-4, 0-4, 1-4, 1-3.
 */
#include <stdio.h>

#define V 5

const char *name[V] = {"Mumbai", "Pune", "Nashik", "Nagpur", "Thane"};
int adj[V][V];
int visited[V];
int stack[V], sp;              /* recursion path, kept only for printing */
int count;

void addEdge(int a, int b) { adj[a][b] = adj[b][a] = 1; }

void clearVisited() {
    for (int i = 0; i < V; i++) visited[i] = 0;
    count = 0;
}

void showGraph() {
    printf("Stations:\n");
    for (int i = 0; i < V; i++) printf("  %d = %s\n", i, name[i]);
    printf("Adjacency matrix:\n    ");
    for (int j = 0; j < V; j++) printf("%d ", j);
    printf("\n");
    for (int i = 0; i < V; i++) {
        printf("  %d ", i);
        for (int j = 0; j < V; j++) printf("%d ", adj[i][j]);
        printf("\n");
    }
}

/* Write "[a b c]" into buf (at least 24 chars). */
void listText(char *buf, int *a, int n) {
    int len = sprintf(buf, "[");
    for (int i = 0; i < n; i++) len += sprintf(buf + len, i ? " %d" : "%d", a[i]);
    sprintf(buf + len, "]");
}

void printList(int *a, int n) {
    char buf[32];
    listText(buf, a, n);
    printf("%s", buf);
}

void bfs(int start) {
    int queue[V], front = 0, rear = 0;
    clearVisited();
    visited[start] = 1;
    queue[rear++] = start;
    printf("Step  Dequeued  Queue after     Visited\n");
    int step = 1;
    while (front < rear) {
        int v = queue[front++];
        count++;
        for (int w = 0; w < V; w++)
            if (adj[v][w] && !visited[w]) {
                visited[w] = 1;
                queue[rear++] = w;
            }
        char q[32];
        listText(q, queue + front, rear - front);
        printf("%-5d %-9d %-16s", step++, v, q);
        printList(visited, V);
        printf("\n");
    }
}

void dfs(int v) {
    visited[v] = 1;
    stack[sp++] = v;
    count++;
    printf("Visit %-2d %-8s stack ", v, name[v]);
    printList(stack, sp);
    printf("\n");
    for (int w = 0; w < V; w++)
        if (adj[v][w] && !visited[w])
            dfs(w);
    sp--;                        /* backtrack: leave v */
}

int readStart() {
    int s;
    printf("Start station (0-%d): ", V - 1);
    if (scanf("%d", &s) != 1 || s < 0 || s >= V) {
        printf("Invalid station\n");
        return -1;
    }
    return s;
}

int main() {
    int choice, s;
    addEdge(0, 1); addEdge(1, 2); addEdge(2, 3); addEdge(3, 4);
    addEdge(0, 4); addEdge(1, 4); addEdge(1, 3);

    printf("Weather Station Network\n");
    while (1) {
        printf("\n1.Show graph 2.BFS 3.DFS 4.Exit\nEnter choice: ");
        if (scanf("%d", &choice) != 1)
            break;
        switch (choice) {
        case 1: showGraph(); break;
        case 2:
            s = readStart();
            if (s < 0) break;
            printf("BFS from %d (%s)\n", s, name[s]);
            bfs(s);
            printf("Reached %d of %d stations\n", count, V);
            break;
        case 3:
            s = readStart();
            if (s < 0) break;
            printf("DFS from %d (%s)\n", s, name[s]);
            clearVisited();
            sp = 0;
            dfs(s);
            printf("Reached %d of %d stations\n", count, V);
            break;
        case 4: printf("Exiting\n"); return 0;
        default: printf("Invalid choice\n");
        }
    }
    return 0;
}
