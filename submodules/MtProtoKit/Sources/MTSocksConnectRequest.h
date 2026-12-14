// SPDX-License-Identifier: MPL-2.0

#import <Foundation/Foundation.h>
#import <arpa/inet.h>

// RFC 1928 CONNECT for a numeric data center address.
static inline NSData * _Nullable MTSocksConnectRequest(NSString * _Nullable ip, uint16_t port) {
    const char *address = ip.UTF8String;
    if (address == NULL) {
        return nil;
    }
    uint8_t bytes[4 + sizeof(struct in6_addr) + 2] = {5, 1, 0};
    size_t size;
    if (inet_pton(AF_INET, address, bytes + 4) == 1) {
        bytes[3] = 1;
        size = sizeof(struct in_addr);
    } else if (inet_pton(AF_INET6, address, bytes + 4) == 1) {
        bytes[3] = 4;
        size = sizeof(struct in6_addr);
    } else {
        return nil;
    }
    bytes[4 + size] = port >> 8;
    bytes[5 + size] = port & 0xff;
    return [NSData dataWithBytes:bytes length:6 + size];
}
