---
title: Mini Project 2
author: Priet Ukani
date: 7 October 2023
---

## Question 1

The code is implementing a data transmission mechanism over UDP (User Datagram Protocol) with manual data sequencing and retransmission to clone some features of TCP (Transmission Control Protocol). Compared to traditional TCP, there are several key differences in how data sequencing and retransmission are handled:

- **Connectionless Protocol:** UDP is connectionless, meaning it does not establish a continuous connection between the sender and receiver like TCP does. Each packet is sent independently without any formal connection setup or teardown phases.

- **Retransmission:** UDP does not provide guaranteed delivery of packets. In TCP, if a packet is lost or not acknowledged, it will be automatically retransmitted until it is successfully delivered. In UDP, the code manually handles retransmission if necessary. A struct containing the data, sequence number, and the total number of packets is sent over UDP, from which the receiver can get the total packets count at first. The code sends the packets in order, after sending some n packets it goes back and checks whether the packets sent some time before are received or not. If not, they are sent again. This way the code does not wait for getting the acknowledgment of a particular packet, rather goes on sending further packets. In TCP, retransmission takes place after some fixed interval of time if acknowledgment is not received. But in this implementation of retransmission of packets with UDP, the time may vary as we are checking and sending the packet again after sending a few packets. This way both the sender and receiver keep the count of packets received sequentially with a hash array showing which sequence number packets have been received. Once a packet with 'i' sequence number is correctly transmitted, `hash[i]` becomes true so that packet is not sent again. If `hash[i]` is false when we check for 'i' next time, then the packet is sent again. This way we can stop the communication when all the `hash[i]` up to the total number of packets becomes true.

- **Lack of Flow Control:** TCP includes flow control mechanisms to ensure that the sender does not overwhelm the receiver with data. UDP does not provide such mechanisms, so it is possible for the sender to send data at a rate that the receiver cannot handle.

## Question 2

To extend the implementation to account for flow control in a UDP-based data transmission system, we can implement a basic flow control mechanism based on a sliding window approach.

- Choosing an appropriate window size, which means how many packets can be in flight (sent but acknowledgment yet not received). This window size should be smaller than the total number of packets and can be updated based on the response from the receiver.

- Only send the packets whose sequence number is not more than window size + (oldest unacknowledged packet). Also, there will be a timer mechanism that will retransmit the packet if not acknowledged in the timeout time interval.

- For better implementing the flow control mechanism, from the sender side, we need to rate of sending the packets based on the receiving speed of the receiver. Before sending a new packet, check if the number of unacknowledged packets is less than the window size (those packets within the window). If it is less than the window size, send the packet; otherwise, wait to receive some acknowledgments of the packets. From the receiver end, send the acknowledgment of the highest in order packet that is received correctly. This informs the sender about the buffer capacity of the receiver. Also, according to the response from the receiver and some algorithm, the window size can be modified for better flow control mechanism.

- A better per-packet interval may be implemented to allow proper retransmission of unacknowledged packets.

These changes will improve reliability and flow control.
