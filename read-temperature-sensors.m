#import <Foundation/Foundation.h>
typedef struct __IOHIDEvent *IOHIDEventRef; typedef struct __IOHIDServiceClient *IOHIDServiceClientRef; typedef struct __IOHIDEventSystemClient *IOHIDEventSystemClientRef;
IOHIDEventSystemClientRef IOHIDEventSystemClientCreate(CFAllocatorRef);
int IOHIDEventSystemClientSetMatching(IOHIDEventSystemClientRef, CFDictionaryRef);
CFArrayRef IOHIDEventSystemClientCopyServices(IOHIDEventSystemClientRef);
IOHIDEventRef IOHIDServiceClientCopyEvent(IOHIDServiceClientRef, int64_t, int32_t, int64_t);
CFTypeRef IOHIDServiceClientCopyProperty(IOHIDServiceClientRef, CFStringRef);
double IOHIDEventGetFloatValue(IOHIDEventRef, int32_t);
int main(void){ @autoreleasepool {
 IOHIDEventSystemClientRef c=IOHIDEventSystemClientCreate(NULL);
 IOHIDEventSystemClientSetMatching(c,(__bridge CFDictionaryRef)@{@"PrimaryUsagePage":@0xff00,@"PrimaryUsage":@5});
 NSArray *s=CFBridgingRelease(IOHIDEventSystemClientCopyServices(c));
 for(id x in s){ IOHIDServiceClientRef r=(__bridge IOHIDServiceClientRef)x; NSString *n=CFBridgingRelease(IOHIDServiceClientCopyProperty(r,CFSTR("Product"))); IOHIDEventRef e=IOHIDServiceClientCopyEvent(r,15,0,0); if(n&&e) printf("%s\t%.1f\n",n.UTF8String,IOHIDEventGetFloatValue(e,15<<16)); if(e) CFRelease(e);} } return 0; }
