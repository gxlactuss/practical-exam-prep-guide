/*
 * Experiment 8: Binary Search Tree ADT using a linked list.
 * Case study: Climate Intelligence for Heatwave Monitoring.
 * Each key is a temperature reading (degrees C). Insert, search, delete,
 * three traversals, minimum and maximum.
 */
#include <stdio.h>
#include <stdlib.h>

struct Node {
    int key;
    struct Node *left, *right;
};

struct Node *root = NULL;

struct Node *newNode(int key) {
    struct Node *n = malloc(sizeof(struct Node));
    n->key = key;
    n->left = n->right = NULL;
    return n;
}

/* Insert key; returns the (possibly new) root of this subtree. */
struct Node *insert(struct Node *node, int key) {
    if (node == NULL) {
        printf("%d inserted\n", key);
        return newNode(key);
    }
    if (key < node->key)
        node->left = insert(node->left, key);
    else if (key > node->key)
        node->right = insert(node->right, key);
    else
        printf("%d already present, duplicates not allowed\n", key);
    return node;
}

struct Node *search(struct Node *node, int key) {
    while (node != NULL && node->key != key)
        node = (key < node->key) ? node->left : node->right;
    return node;
}

struct Node *minNode(struct Node *node) {
    while (node->left != NULL)
        node = node->left;
    return node;
}

struct Node *maxNode(struct Node *node) {
    while (node->right != NULL)
        node = node->right;
    return node;
}

/* Delete key; returns the new root of this subtree. */
struct Node *delete(struct Node *node, int key) {
    if (node == NULL) {
        printf("%d not found, nothing deleted\n", key);
        return NULL;
    }
    if (key < node->key) {
        node->left = delete(node->left, key);
    } else if (key > node->key) {
        node->right = delete(node->right, key);
    } else if (node->left == NULL && node->right == NULL) {
        printf("%d deleted (leaf)\n", key);
        free(node);
        return NULL;
    } else if (node->left == NULL || node->right == NULL) {
        struct Node *child = node->left ? node->left : node->right;
        printf("%d deleted (one child, replaced by %d)\n", key, child->key);
        free(node);
        return child;
    } else {
        struct Node *succ = minNode(node->right);   /* inorder successor */
        printf("%d deleted (two children, replaced by inorder successor %d)\n",
               key, succ->key);
        node->key = succ->key;
        /* now remove the successor from the right subtree (silently) */
        struct Node **link = &node->right;
        while ((*link)->left != NULL)
            link = &(*link)->left;
        struct Node *s = *link;
        *link = s->right;
        free(s);
    }
    return node;
}

void inorder(struct Node *n)   { if (n) { inorder(n->left);  printf("%d ", n->key); inorder(n->right); } }
void preorder(struct Node *n)  { if (n) { printf("%d ", n->key); preorder(n->left); preorder(n->right); } }
void postorder(struct Node *n) { if (n) { postorder(n->left); postorder(n->right); printf("%d ", n->key); } }

/* Sideways picture: right subtree on top, root at the left. */
void show(struct Node *n, int depth) {
    if (n == NULL) return;
    show(n->right, depth + 1);
    printf("%*s%d\n", depth * 4, "", n->key);
    show(n->left, depth + 1);
}

int main() {
    int choice, key;
    struct Node *p;

    printf("Temperature BST\n");
    printf("1.Insert 2.Search 3.Delete 4.Traversals 5.Min/Max 6.Show tree 7.Exit\n");
    while (1) {
        printf("Enter choice: ");
        if (scanf("%d", &choice) != 1)
            break;
        switch (choice) {
        case 1:
            printf("Temperature to insert: ");
            scanf("%d", &key);
            root = insert(root, key);
            break;
        case 2:
            printf("Temperature to search: ");
            scanf("%d", &key);
            printf(search(root, key) ? "%d found\n" : "%d not found\n", key);
            break;
        case 3:
            printf("Temperature to delete: ");
            scanf("%d", &key);
            root = delete(root, key);
            break;
        case 4:
            if (root == NULL) { printf("Tree is empty\n"); break; }
            printf("Inorder  : "); inorder(root);   printf("\n");
            printf("Preorder : "); preorder(root);  printf("\n");
            printf("Postorder: "); postorder(root); printf("\n");
            break;
        case 5:
            if (root == NULL) { printf("Tree is empty\n"); break; }
            p = minNode(root); printf("Minimum: %d\n", p->key);
            p = maxNode(root); printf("Maximum: %d\n", p->key);
            break;
        case 6:
            if (root == NULL) { printf("Tree is empty\n"); break; }
            show(root, 0);
            break;
        case 7: printf("Exiting\n"); return 0;
        default: printf("Invalid choice\n");
        }
    }
    return 0;
}
