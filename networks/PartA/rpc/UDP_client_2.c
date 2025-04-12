#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <netinet/in.h>
#include <arpa/inet.h>

int main(int argc, char **argv)
{

    char *ip = "127.0.0.1";
    int port = 12346;

    int sockfd;
    struct sockaddr_in addr;
    char buffer[1024];
    socklen_t addr_size;

    sockfd = socket(AF_INET, SOCK_DGRAM, 0);
    memset(&addr, '\0', sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_port = htons(port);
    addr.sin_addr.s_addr = inet_addr(ip);

    //   bzero(buffer, 1024);
    //   strcpy(buffer, "Hello, World!");
    //   sendto(sockfd, buffer, 1024, 0, (struct sockaddr*)&addr, sizeof(addr));
    //   printf("[+]Data send: %s\n", buffer);
    while (1)
    {
        bzero(buffer, 1024);
        printf("Enter choice(rock, paper, scissors) (or 'quit' to quit): ");
        fgets(buffer, sizeof(buffer), stdin);

        if (strcmp(buffer, "quit\n") == 0)
        {
            break;
        }
        
        sendto(sockfd, buffer, 1024, 0, (struct sockaddr *)&addr, sizeof(addr));

        char buffer2[1024];
        ssize_t recv_bytes1 = recvfrom(sockfd, buffer2, 1024, 0, (struct sockaddr *)&addr, &addr_size);
        if (recv_bytes1 != 0)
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
        // send(sock, resp, strlen(resp), 0);
  sendto(sockfd, resp, 1024, 0, (struct sockaddr*)&addr, sizeof(addr));
        
                char temp[1024];
        ssize_t recv_bytes2 = recvfrom(sockfd, temp, 1024, 0, (struct sockaddr *)&addr, &addr_size);
                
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

    //   bzero(buffer, 1024);
    //   addr_size = sizeof(addr);
    //   recvfrom(sockfd, buffer, 1024, 0, (struct sockaddr*)&addr, &addr_size);
    //   printf("[+]Data recv: %s\n", buffer);

    return 0;
}