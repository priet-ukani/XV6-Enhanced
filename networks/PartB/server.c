#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <arpa/inet.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <time.h>
#include <stdbool.h>
#include <sys/time.h>

#define SERVER_IP "127.0.0.1"
#define SERVER_PORT 12345
// this is the size of chunks 
#define CHUNK_SIZE 12
#define TIMEOUT_SEC 0
#define TIMEOUT_USEC 100000

struct sockaddr_in server_addr, client_addr;
socklen_t addr_len = sizeof(client_addr);

struct PacketChunk
{
    int seq_num;
    int total_chunks;
    char data[CHUNK_SIZE];
};


void send_chunk(int socket, struct PacketChunk *packet)
{
    sendto(socket, packet, sizeof(struct PacketChunk), 0, (struct sockaddr *)&server_addr, addr_len);
}

void send_chunk_1(int socket, struct PacketChunk *packet, struct sockaddr_in client_addr)
{
    sendto(socket, packet, sizeof(struct PacketChunk), 0, (struct sockaddr *)&client_addr, sizeof(client_addr));
}

void receive_data_____function()
{
      int server_socket;

    // Create a UDP socket
    server_socket = socket(AF_INET, SOCK_DGRAM, 0);
    if (server_socket == -1)
    {
        perror("Socket creation failed");
        exit(1);
    }

    // Initialize server address
    server_addr.sin_family = AF_INET;
    server_addr.sin_port = htons(SERVER_PORT);
    server_addr.sin_addr.s_addr = inet_addr(SERVER_IP);

    if (bind(server_socket, (struct sockaddr *)&server_addr, sizeof(server_addr)) == -1)
    {
        perror("Socket binding failed");
        exit(1);
    }

    struct PacketChunk received_chunks[CHUNK_SIZE];
    int total_chunks = 0;

    bool yet_not_recieved = false;
    int *done_hash;
    int c = 0;
    while (1)
    {
        c++;
        struct PacketChunk packet;

        recvfrom(server_socket, &packet, sizeof(struct PacketChunk), 0, (struct sockaddr *)&client_addr, &addr_len);

        if (yet_not_recieved == false)
        {
            total_chunks = packet.total_chunks;
            done_hash = (int *)malloc(sizeof(int) * (total_chunks + 5));
            for (int i = 0; i < total_chunks + 5; i++)
            {
                done_hash[i] = 0;
            }
            yet_not_recieved = true;
        }

        received_chunks[packet.seq_num] = packet;

        // recieved packet data 
        // printf("%s\n", packet.data);
        
        
        
        // if (c % 4 != 0)
        // {
            send_chunk_1(server_socket, &packet, client_addr);
            done_hash[packet.seq_num] = 1;
        // }



        // Check if all packets have been received
        int received_count = 0;
        for (int i = 0; i < total_chunks + 5; i++)
        {
            if (done_hash[i] == 1)
            {
                received_count++;
            }
        }

        if (received_count == total_chunks)
        {
            // printf("%d", received_count);
            break;
        }
    }

    // Reconstruct and display the received text
    char received_text[total_chunks * CHUNK_SIZE];
    memset(received_text, 0, sizeof(received_text));

    for (int i = 0; i < total_chunks; i++)
    {
        strcat(received_text, received_chunks[i].data);
    }

    printf("Received Text:\n%s\n", received_text);

    // Send a response to the client
    const char *response = "Server received the data successfully.";
    struct PacketChunk response_packet;
    response_packet.seq_num = -1;     // Using -1 as the sequence number for the response
    response_packet.total_chunks = 1; // Total chunks for the response
    strncpy(response_packet.data, response, CHUNK_SIZE);

    // send_chunk_1(server_socket, &response_packet, client_addr);

    close(server_socket);
    return;
}

void send_data______function()
{
    printf("Welcome. Here for demonstration send the data from the client to the server. But the other side even works as acknowledgement is sent by the server to the client. Enter a data string to send. (The chunk size is of 12 characters)\n");
    int client_socket;
    struct timeval timeout;
    fd_set readfds;
    srand(time(0));

    // Create a UDP socket
    client_socket = socket(AF_INET, SOCK_DGRAM, 0);
    if (client_socket == -1)
    {
        perror("Socket creation failed");
        exit(1);
    }

    // Initialize server address
    server_addr.sin_family = AF_INET;
    server_addr.sin_port = htons(SERVER_PORT);
    server_addr.sin_addr.s_addr = inet_addr(SERVER_IP);

    char *data = (char *)malloc(sizeof(char) * 10240);
    printf("Enter data you want to send to the server:- ");
    gets(data);

    // printf("%s %d", data,strlen(data));

    int total_chunks = (strlen(data) + CHUNK_SIZE - 1) / CHUNK_SIZE;

    int *ack_hash = (int *)malloc(sizeof(int) * (total_chunks + 5));
    int *sent_once = (int *)malloc(sizeof(int) * (total_chunks + 5));

    memset(ack_hash, 0, sizeof(int) * (total_chunks + 5));
    memset(sent_once, 0, sizeof(int) * (total_chunks + 5));
    // Initialize the timeout
    timeout.tv_sec = TIMEOUT_SEC;
    timeout.tv_usec = TIMEOUT_USEC;

    int counter = 0;
    while (1)
    {
        counter++;
        for (int seq_num = 0; seq_num < total_chunks; seq_num++)
        {
            if (ack_hash[seq_num])
                continue; // already recieved

            int save_seq_num = seq_num;
            int iterable = total_chunks / 20;
            bool again = false;
            for (int j = 0; j < iterable; j++)
            {
                int prev_ind = seq_num - (j * 20);
                while (prev_ind < 0)
                {
                    prev_ind += 20; // to make ind positive
                }
                if (ack_hash[prev_ind] == 0 && sent_once[prev_ind] == 1)
                {
                    seq_num = prev_ind;
                    again = true;
                    break;
                }
            }

            int start = seq_num * CHUNK_SIZE;
            int end = start + CHUNK_SIZE;
            char chunk[CHUNK_SIZE];
            strncpy(chunk, &data[start], CHUNK_SIZE);
            chunk[end - start] = '\0';

            struct PacketChunk packet;
            packet.seq_num = seq_num;
            packet.total_chunks = total_chunks;
            strcpy(packet.data, chunk);

            send_chunk(client_socket, &packet);
            sent_once[packet.seq_num] = 1;

            // Set up the readfds for select
            FD_ZERO(&readfds);
            FD_SET(client_socket, &readfds);

            // Wait for ACK or timeout
            int select_result = select(client_socket + 1, &readfds, NULL, NULL, &timeout);

            if (select_result > 0 && FD_ISSET(client_socket, &readfds))
            {
                // ACK received
                struct PacketChunk ack_packet;
                recvfrom(client_socket, &ack_packet, sizeof(struct PacketChunk), 0, NULL, NULL);

                ack_hash[ack_packet.seq_num] = 1;
                // if (ack_packet.seq_num == seq_num) {
                //     ack_received = true;
                // }
            }
            // }

            usleep(100000);
            seq_num = save_seq_num;
            if (again)
                seq_num--;
        }
        int ack_recieved_count = 0;
        for (int i = 0; i < total_chunks + 5; i++)
        {
            if (ack_hash[i] == 1)
                ack_recieved_count++;
        }
        if (ack_recieved_count == total_chunks)
            break;
    }

    printf("Sent all data successfully. \n");
    close(client_socket);
    return ;
}




int main()
{
     char choice[10];
    printf("Enter choice(send or recieve): ");
    gets(choice);
    // printf("%s", choice);
    if(strcmp(choice, "recieve")==0)
    {
       receive_data_____function();
    }
    else if(strcmp(choice, "send")==0)
    {
        send_data______function();
    }
    else
    {
        puts("Wrong choice.\n Try running program again.\n");
    }
    return 0;
}
