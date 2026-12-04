// EDITABLE HOST MAP — edit old/new hostnames here; keep them hostname-only.
static NSDictionary *const HostMap = @{
@"api.musical.ly": @"yourname.pythonanywhere.com",
@"www.musical.ly": @"yourname.pythonanywhere.com"
};
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
static NSURL *RedirectURL(NSURL *url) {
if (!url.host) return url;
NSString *host = HostMap[[url.host lowercaseString]];
if (!host) return url;
NSURLComponents *c = [NSURLComponents componentsWithURL:url resolvingAgainstBaseURL:NO];
c.host = host; // Preserve scheme, path, query and port; use HTTPS for TLS-valid replacement hosts.
return c.URL ?: url;
}
%hook NSURLRequest
- (NSURL *)URL { return RedirectURL(%orig); }
%end
%hook NSMutableURLRequest
- (void)setURL:(NSURL *)url { %orig(RedirectURL(url)); }
%end
%hook NSURLSession
- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request {
NSMutableURLRequest *r=[request mutableCopy]; r.URL=RedirectURL(request.URL); return %orig(r);
}
- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request completionHandler:(void (^)(NSData *,NSURLResponse *,NSError *))handler {
NSMutableURLRequest *r=[request mutableCopy]; r.URL=RedirectURL(request.URL); return %orig(r,handler);
}
- (NSURLSessionUploadTask *)uploadTaskWithRequest:(NSURLRequest *)request fromFile:(NSURL *)fileURL completionHandler:(void (^)(NSData *,NSURLResponse *,NSError *))handler {
NSMutableURLRequest *r=[request mutableCopy]; r.URL=RedirectURL(request.URL); return %orig(r,fileURL,handler);
}
%end
%ctor { @autoreleasepool { %init; } }