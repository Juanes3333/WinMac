#import <Cocoa/Cocoa.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>
#include <stdatomic.h>
#define N 360
static double T[N]; static _Atomic int got;
static int cmp(const void*a,const void*b){double x=*(double*)a,y=*(double*)b;return x<y?-1:x>y;}
static void run(CAMetalLayer*l,id<MTLCommandQueue>q,const char*name,int mode){
 atomic_store(&got,0); memset(T,0,sizeof T);
 double step=1.0/90, t0=CACurrentMediaTime()+0.2;
 for(int i=0;i<N;i++){@autoreleasepool{
  double due=t0+i*step;
  while(CACurrentMediaTime()<due-0.020) usleep(500);
  id<CAMetalDrawable> d=[l nextDrawable]; if(!d){atomic_fetch_add(&got,1);continue;}
  id<MTLCommandBuffer> cb=[q commandBuffer];
  MTLRenderPassDescriptor*p=[MTLRenderPassDescriptor new];
  p.colorAttachments[0].texture=d.texture;p.colorAttachments[0].loadAction=MTLLoadActionClear;
  p.colorAttachments[0].clearColor=MTLClearColorMake((i%3)*.15,.1,.1,1);p.colorAttachments[0].storeAction=MTLStoreActionStore;
  [[cb renderCommandEncoderWithDescriptor:p] endEncoding];
  int k=i;[d addPresentedHandler:^(id<MTLDrawable> x){T[k]=x.presentedTime;atomic_fetch_add(&got,1);}];
  if(mode==0)[cb presentDrawable:d atTime:due];
  else if(mode==1)[cb presentDrawable:d afterMinimumDuration:step];
  else { while(CACurrentMediaTime()<due) usleep(200); [cb presentDrawable:d]; }
  [cb commit];
 }

 }
 for(int i=0;i<200&&atomic_load(&got)<N;i++) usleep(5000);
 double v[N];int n=0,drop=0,h[12]={0};
 for(int i=31;i<N;i++){ if(T[i]>0&&T[i-1]>0){double ms=(T[i]-T[i-1])*1000;v[n++]=ms;int b=(int)llround(ms/(1000.0/240));if(b<0)b=0;if(b>11)b=11;h[b]++;} else drop++; }
 if(!n){printf("%s: no timestamps\n",name);return;}
 double sum=0;for(int i=0;i<n;i++)sum+=v[i];qsort(v,n,sizeof*v,cmp);
 printf("%-28s n=%d dropped=%d mean=%.3f fps=%.1f p50=%.3f p95=%.3f p99=%.3f max=%.3f | 1/240 units:",name,n,drop,sum/n,1000*n/sum,v[n/2],v[n*95/100],v[n*99/100],v[n-1]);
 for(int b=0;b<12;b++)if(h[b])printf(" %d:%d",b,h[b]);printf("\n");fflush(stdout);
}
int main(void){@autoreleasepool{
 [NSApplication sharedApplication];[NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];[NSApp finishLaunching];
 NSScreen*s=NSScreen.mainScreen;
 NSWindow*w=[[NSWindow alloc]initWithContentRect:NSMakeRect(100,100,960,540) styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskResizable backing:NSBackingStoreBuffered defer:NO];
 w.collectionBehavior=NSWindowCollectionBehaviorFullScreenPrimary;
 NSView*v=w.contentView;v.wantsLayer=YES;CAMetalLayer*l=[CAMetalLayer layer];l.device=MTLCreateSystemDefaultDevice();
 l.pixelFormat=MTLPixelFormatBGRA8Unorm;l.drawableSize=CGSizeMake(1920,1080);l.maximumDrawableCount=3;v.layer=l;
 [w makeKeyAndOrderFront:nil];[NSApp activateIgnoringOtherApps:YES];
 id<MTLCommandQueue>q=[l.device newCommandQueue];
 static const char*names[]={"atTime","afterMinimumDuration","present-at-due"};
 dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE,0),^{
  for(int kind=1;kind<3;kind++){
   dispatch_sync(dispatch_get_main_queue(),^{
    if(kind==1){[w toggleFullScreen:nil];}
    else {[w toggleFullScreen:nil];}
   });
   sleep(3);
   if(kind==2){dispatch_sync(dispatch_get_main_queue(),^{w.styleMask=NSWindowStyleMaskBorderless;[w setFrame:s.frame display:YES];w.level=NSMainMenuWindowLevel+1;[w makeKeyAndOrderFront:nil];});sleep(2);}
   printf("state fullscreen=%d visible=%d active=%d\n",(w.styleMask&NSWindowStyleMaskFullScreen)!=0,(w.occlusionState&NSWindowOcclusionStateVisible)!=0,NSApp.active);
   for(int m=0;m<3;m++){char nm[64];snprintf(nm,64,"%s %s",kind==1?"fullscreen":"borderless",names[m]);run(l,q,nm,m);}
  }
  exit(0);
 });
 [NSApp run];
}}
