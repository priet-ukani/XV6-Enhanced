#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <arpa/inet.h>

int main()
{
    char *ip = "127.0.0.1";
    int port = 12346;
    int sock;
    struct sockaddr_in addr;
    socklen_t addr_size;
    char buffer[1024];
    int n;

    sock = socket(AF_INET, SOCK_STREAM, 0);
    if (sock < 0)
    {
        perror("[-]Socket error");
        exit(1);
    }

    memset(&addr, '\0', sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_port = htons(port);
    addr.sin_addr.s_addr = inet_addr(ip);

    int response = connect(sock, (struct sockaddr *)&addr, sizeof(addr));
    if (response < 0)
    {
        perror("Error connecting to server");
        exit(1);
    }
    else
    {
        printf("Connected to the server.\n");
    }

    while (1)
    {
        bzero(buffer, 1024);
        printf("Enter choice(rock, paper, scissors) (or 'quit' to quit): ");
        fgets(buffer, sizeof(buffer), stdin);

        if (strcmp(buffer, "quit\n") == 0)
        {
            break;
        }

        send(sock, buffer, strlen(buffer), 0);
        char buffer2[1024];
        ssize_t response1 = recv(sock, buffer2, sizeof(char) * 1024, 0);
        if (response1 > 0)
        {
            printf("Result : %s\n", buffer2);
        }
        else
        {
            printf("Error receiving data from server\n");
        }
        
              char resp[1024];
        printf("Do you want to play again(type 'Yes'): ");
        fgets(resp, sizeof(resp), stdin);
        send(sock, resp, strlen(resp), 0);
                char temp[1024];
        ssize_t response2 = recv(sock, temp, sizeof(char) * 1024, 0);
        // puts(temp);
        if(temp[0]=='0') break;
        else continue;
        
        // if ((resp[0] == 'Y' || resp[0] == 'y') &&
        //     (resp[1] == 'E' || resp[1] == 'e') &&
        //     (resp[2] == 'S' || resp[2] == 's'))
        // {
        //     continue;
        // }
        // else
        // {
        //     printf("Bye Bye closing game.\n");
        //     break;
        // }
    }
    close(sock);

    return 0;
}