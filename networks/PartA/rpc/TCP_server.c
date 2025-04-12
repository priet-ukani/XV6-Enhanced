#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <arpa/inet.h>

int winner(char *client1, char *client2)
{
    if (strcmp(client1, client2) == 0)
    {
        // draw game
        return 0;
    }
    else if (
        (strcmp(client1, "rock\n") == 0 && strcmp(client2, "scissors\n") == 0) ||
        (strcmp(client1, "scissors\n") == 0 && strcmp(client2, "paper\n") == 0) ||
        (strcmp(client1, "paper\n") == 0 && strcmp(client2, "rock\n") == 0))
    {
        // first player wins
        return 1;
    }
    else if (
        (strcmp(client2, "rock\n") == 0 && strcmp(client1, "scissors\n") == 0) ||
        (strcmp(client2, "scissors\n") == 0 && strcmp(client1, "paper\n") == 0) ||
        (strcmp(client2, "paper\n") == 0 && strcmp(client1, "rock\n") == 0))
    {
        // second player wins
        return 2;
    }
    else if (
        (strcmp(client1, "rock\n") != 0) && (strcmp(client1, "scissors\n") != 0) && (strcmp(client1, "rock\n") != 0))
    {
        // wrong choice by client A
        return 3;
    }
    else if (
        (strcmp(client2, "rock\n") != 0) && (strcmp(client2, "scissors\n") != 0) && (strcmp(client2, "rock\n") != 0))
    {
        // wrong choice by client B
        return 4;
    }
    else
    {
        // some other error
        return 5;
    }
}

int main()
{
    char *ip = "127.0.0.1";
    int port1 = 12345;
    int port2 = 12346;
    int server_socket1, server_socket2;
    int client_socket1, client_socket2;
    struct sockaddr_in server_addr1, server_addr2;
    struct sockaddr_in client_addr1, client_addr2;
    socklen_t client_addr_len1 = sizeof(client_addr1);
    socklen_t client_addr_len2 = sizeof(client_addr2);
    char buffer1[1024];
    char buffer2[1024];

    server_socket1 = socket(AF_INET, SOCK_STREAM, 0);
    server_socket2 = socket(AF_INET, SOCK_STREAM, 0);

    if (server_socket1 < 0 || server_socket2 < 0)
    {
        perror("[-]Socket error");
        exit(1);
    }

    server_addr1.sin_family = AF_INET;
    server_addr1.sin_port = htons(port1);
    server_addr1.sin_addr.s_addr = inet_addr(ip);

    server_addr2.sin_family = AF_INET;
    server_addr2.sin_port = htons(port2);
    server_addr2.sin_addr.s_addr = inet_addr(ip);

    int n1 = bind(server_socket1, (struct sockaddr *)&server_addr1, sizeof(server_addr1));
    int n2 = bind(server_socket2, (struct sockaddr *)&server_addr2, sizeof(server_addr2));

    if (n1 < 0 || n2 < 0)
    {
        perror("Error binding socket 1");
        exit(1);
    }

    int response1 = listen(server_socket1, 5);
    int response2 = listen(server_socket2, 5);

    if (response1 < 0 || response2 < 0)
    {
        perror("Error listening");
        exit(1);
    }

    client_socket1 = accept(server_socket1, (struct sockaddr *)&client_addr1, &client_addr_len1);
    if (client_socket1 == -1)
    {
        perror("Error accepting connection 1");
        exit(1);
    }
    else
    {
        printf("Accepted connection from client 1\n");
    }

    client_socket2 = accept(server_socket2, (struct sockaddr *)&client_addr2, &client_addr_len2);
    if (client_socket2 == -1)
    {
        perror("Error accepting connection 2");
        exit(1);
    }
    else
    {
        printf("Accepted connection from client 2\n");
    }

    while (1)
    {
        ssize_t recv_bytes1 = recv(client_socket1, buffer1, sizeof(buffer1), 0);
        if (recv_bytes1 < 0)
        {
            perror("Error in recieving data from Client A.");
            break;
        }
        else
        {
            printf("First Player choice : %s\n", buffer1);
        }

        ssize_t recv_bytes2 = recv(client_socket2, buffer2, sizeof(buffer2), 0);
        if (recv_bytes2 < 0)
        {
            perror("Error in recieving data from Client B.");
            break;
        }
        else
        {
            printf("Second Player choice : %s\n", buffer2);
        }
        // printf("%s %s",buffer1, buffer2);
        int ans = winner(buffer1, buffer2);
        char result[1024];
        char response_to_A[1024];
        char response_to_B[1024];

        if (ans == 0)
        {
            strcpy(result, "Draw");
            strcpy(response_to_A, "The game is a draw.");
            strcpy(response_to_B, "The game is a draw.");
        }
        else if (ans == 1)
        {
            strcpy(result, "First player wins");
            strcpy(response_to_A, "You win.");
            strcpy(response_to_B, "You lose.");
        }
        else if (ans == 2)
        {
            strcpy(result, "Second player wins");
            strcpy(response_to_A, "You lose.");
            strcpy(response_to_B, "You win.");
        }
        else if (ans == 3)
        {
            strcpy(result, "Wrong choice by First player");
            strcpy(response_to_A, "Wrong choice.");
            strcpy(response_to_B, "You win.");
        }
        else if (ans == 4)
        {
            strcpy(result, "Wrong choice by Second player");
            strcpy(response_to_A, "You win.");
            strcpy(response_to_B, "Wrong choice.");
        }
        else
        {
            strcpy(result, "Some other error");
            strcpy(response_to_A, "Some other error.");
            strcpy(response_to_B, "Some other error.");
        }
        send(client_socket1, response_to_A, sizeof(response_to_A), 0);
        send(client_socket2, response_to_B, sizeof(response_to_B), 0);

        printf("%s\n", result);

        char resp[1024];
        ssize_t recv_bytes3 = recv(client_socket1, resp, sizeof(resp), 0);
        // puts(resp);
        int fl=0;
        if (recv_bytes3 < 0)
        {
            perror("Error in recieving data from Client A.");
            break;
        }
        else
        {
            if ((resp[0] == 'Y' || resp[0] == 'y') &&
                (resp[1] == 'E' || resp[1] == 'e') &&
                (resp[2] == 'S' || resp[2] == 's'))
            {
                fl++;
            }
            else
            {
                printf("Bye Bye closing game.\n");
                // break;
            }
        }
        char resp2[1024];
        ssize_t recv_bytes4 = recv(client_socket2, resp2, sizeof(resp2), 0);
        // puts(resp2);
        if (recv_bytes4 < 0)
        {
            perror("Error in recieving data from Client B.");
            // break;
        }
        else
        {
            if ((resp2[0] == 'Y' || resp2[0] == 'y') &&
                (resp2[1] == 'E' || resp2[1] == 'e') &&
                (resp2[2] == 'S' || resp2[2] == 's'))
            {
                fl++;
            }
            else
            {
                printf("Bye Bye closing game.\n");
                // break;
            }
        }
        if(fl==2)
        {
            char ok[10]="1";
            send(client_socket1, ok, sizeof(response_to_A), 0);
            send(client_socket2, ok, sizeof(response_to_B), 0);
        }
        else
        {
                        char ok[10]="0";

            send(client_socket1, ok, sizeof(response_to_A), 0);
            send(client_socket2, ok, sizeof(response_to_B), 0);
            break;
        }
    }

    close(client_socket1);
    close(client_socket2);
    close(server_socket1);
    close(server_socket2);

    return 0;
}