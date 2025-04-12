#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <netinet/in.h>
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

int main(int argc, char **argv)
{
    char *ip = "127.0.0.1";
    int port = 12345;
    int port2 = 12346;

    int sockfd1;
    int sockfd2;
    struct sockaddr_in server_addr1, client_addr1;
    struct sockaddr_in server_addr2, client_addr2;
    char buffer[1024];
    char buffer2[1024];
    socklen_t addr_size;
    socklen_t addr_size2;
    int n;

    sockfd1 = socket(AF_INET, SOCK_DGRAM, 0);
    if (sockfd1 < 0)
    {
        perror("[-]socket error");
        exit(1);
    }
    sockfd2 = socket(AF_INET, SOCK_DGRAM, 0);
    if (sockfd2 < 0)
    {
        perror("[-]socket error");
        exit(1);
    }

    memset(&server_addr1, '\0', sizeof(server_addr1));
    server_addr1.sin_family = AF_INET;
    server_addr1.sin_port = htons(port);
    server_addr1.sin_addr.s_addr = inet_addr(ip);

    memset(&server_addr2, '\0', sizeof(server_addr2));
    server_addr2.sin_family = AF_INET;
    server_addr2.sin_port = htons(port2);
    server_addr2.sin_addr.s_addr = inet_addr(ip);

    n = bind(sockfd1, (struct sockaddr *)&server_addr1, sizeof(server_addr1));
    if (n < 0)
    {
        perror("[-]bind error");
        exit(1);
    }
    printf("[+]Bind UDP Port %d\n", port);
    int n2;
    n2 = bind(sockfd2, (struct sockaddr *)&server_addr2, sizeof(server_addr2));
    if (n2 < 0)
    {
        perror("[-]bind error");
        exit(1);
    }
    printf("[+]Bind UDP Port %d\n", port2);

    while (1)
    {

        bzero(buffer, 1024);
        addr_size = sizeof(client_addr1);
        recvfrom(sockfd1, buffer, 1024, 0, (struct sockaddr *)&client_addr1, &addr_size);
        printf("[+]Client 1: %s", buffer);

        bzero(buffer2, 1024);
        addr_size2 = sizeof(client_addr2);
        recvfrom(sockfd2, buffer2, 1024, 0, (struct sockaddr *)&client_addr2, &addr_size);
        printf("[+]Client 2: %s", buffer2);

        char result[1024];
        char response_to_A[1024];
        char response_to_B[1024];
        int res = winner(buffer, buffer2);
        if (res == 0)
        {
            strcpy(result, "Draw game");
            strcpy(response_to_A, "Draw game");
            strcpy(response_to_B, "Draw game");
        }
        else if (res == 1)
        {
            strcpy(result, "Client 1 Wins");
            strcpy(response_to_A, "You Win");
            strcpy(response_to_B, "You Lose");
        }
        else if (res == 2)
        {
            strcpy(result, "Client 2 Wins");
            strcpy(response_to_A, "You Lose");
            strcpy(response_to_B, "You Win");
        }
        else if (res == 3)
        {
            strcpy(result, "Wrong choice by client A");
            strcpy(response_to_A, "Wrong choice");
            strcpy(response_to_B, "You Win");
        }
        else if (res == 4)
        {
            strcpy(result, "Wrong choice by client B");
            strcpy(response_to_A, "You Win");
            strcpy(response_to_B, "Wrong choice");
        }
        else
        {
            strcpy(result, "Some other error");
            strcpy(response_to_A, "Some other error");
            strcpy(response_to_B, "Some other error");
        }
        printf("Result : %s\n", result);
        sendto(sockfd1, response_to_A, 1024, 0, (struct sockaddr *)&client_addr1, sizeof(client_addr1));
        sendto(sockfd2, response_to_B, 1024, 0, (struct sockaddr *)&client_addr2, sizeof(client_addr2));
        char resp[1024];
        // ssize_t recv_bytes3 = recv(client_socket1, resp, sizeof(resp), 0);
        ssize_t recv_bytes3 = recvfrom(sockfd1, resp, sizeof(resp), 0, (struct sockaddr *)&client_addr1, &addr_size);
        // puts(resp);
        int fl = 0;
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
        // ssize_t recv_bytes4 = recv(client_socket2, resp2, sizeof(resp2), 0);
        ssize_t recv_bytes4 = recvfrom(sockfd2, resp2, sizeof(resp2), 0, (struct sockaddr *)&client_addr2, &addr_size2);
        // puts(resp2);
        if (recv_bytes4 < 0)
        {
            perror("Error in recieving data from Client B.");
            break;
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
        if (fl == 2)
        {
            char ok[10] = "1";
        sendto(sockfd1, ok, 1024, 0, (struct sockaddr *)&client_addr1, sizeof(client_addr1));
        sendto(sockfd2, ok, 1024, 0, (struct sockaddr *)&client_addr2, sizeof(client_addr2));
        }
        else
        {
            char ok[10] = "0";

        sendto(sockfd1, ok, 1024, 0, (struct sockaddr *)&client_addr1, sizeof(client_addr1));
        sendto(sockfd2, ok, 1024, 0, (struct sockaddr *)&client_addr2, sizeof(client_addr2));
            break;
        }
    }

    //   bzero(buffer, 1024);
    //   strcpy(buffer, "Welcome to the UDP Server.");
    //   sendto(sockfd1, buffer, 1024, 0, (struct sockaddr*)&client_addr1, sizeof(client_addr1));
    //   printf("[+]Data send: %s\n", buffer);

    return 0;
}