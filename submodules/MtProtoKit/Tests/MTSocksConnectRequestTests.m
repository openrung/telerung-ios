// SPDX-License-Identifier: MPL-2.0

#import <XCTest/XCTest.h>
#import "MTSocksConnectRequest.h"

@interface MTSocksConnectRequestTests : XCTestCase
@end

@implementation MTSocksConnectRequestTests

- (void)testNumericDataCenterAddresses {
    const uint8_t v4[] = {5, 1, 0, 1, 192, 0, 2, 1, 1, 187};
    const uint8_t v6[] = {5, 1, 0, 4, 0x20, 1, 0x0d, 0xb8, 0, 0, 0, 0,
                          0, 0, 0, 0, 0, 0, 0, 1, 1, 187};
    XCTAssertEqualObjects(MTSocksConnectRequest(@"192.0.2.1", 443), [NSData dataWithBytes:v4 length:sizeof(v4)]);
    XCTAssertEqualObjects(MTSocksConnectRequest(@"2001:db8::1", 443), [NSData dataWithBytes:v6 length:sizeof(v6)]);
    XCTAssertNil(MTSocksConnectRequest(@"invalid", 443));
    XCTAssertNil(MTSocksConnectRequest(nil, 443));
}

@end
