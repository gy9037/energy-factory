/* Test-only, same-Godot-PID positive controls. No product code or class registration.
 * ABI layout reference: Godot 4.3 core/extension/gdextension_interface.h:624-679
 * https://github.com/godotengine/godot/blob/4.3/core/extension/gdextension_interface.h
 * These locally named ABI declarations describe the C entry contract; no SDK downloaded.
 * The init entry runs only when the test explicitly loads its external .gdextension.
 */
#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <pthread.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <unistd.h>

typedef void (*RIOFunction)(void);
typedef RIOFunction (*RIOGetProc)(const char *);
typedef struct {
    int minimum_level;
    void *userdata;
    void (*initialize)(void *, int);
    void (*deinitialize)(void *, int);
} RIOInitialization;

static void idle(void *data, int level) { (void)data; (void)level; }

static bool safe_word(const char *s) {
    if (!s || !*s || strlen(s)>24) return false;
    for (; *s; ++s) if (!((*s>='0' && *s<='9') || (*s>='a' && *s<='z'))) return false;
    return true;
}

static bool safe_root(const char *s) {
    if (!s || s[0]!='/' || !s[1] || strlen(s)>=PATH_MAX) return false;
    const char *part=s+1;
    for (const unsigned char *p=(const unsigned char *)part; ; ++p) {
        if (*p && (*p<0x20 || *p==0x7f)) return false;
        if (!*p || *p=='/') {
            size_t n=(const char *)p-part;
            if (!n || (n==1 && part[0]=='.') || (n==2 && part[0]=='.' && part[1]=='.')) return false;
            if (!*p) return true;
            part=(const char *)p+1;
        }
    }
}

__attribute__((visibility("default")))
uint8_t read_io_entry(RIOGetProc get_proc, void *library, RIOInitialization *init) {
    (void)get_proc; (void)library;
    init->minimum_level=2; init->userdata=NULL;
    init->initialize=idle; init->deinitialize=idle;
    const char *root=getenv("FT08_IO_ROOT"), *nonce=getenv("FT08_IO_NONCE"), *phase=getenv("FT08_IO_PC");
    int file_fd=-1, listener=-1, client=-1, accepted=-1, saved_errno=0;
    bool success=false, file_live=false; const char *step="validate";
    unsigned char data[65536]; memset(data,0x5a,sizeof(data));
    char path[PATH_MAX], name[80]={0}, report[1024];
    void *mapping=MAP_FAILED; volatile unsigned int sum=0;
    struct stat st; uint64_t tid=0; unsigned int port=0;
    pthread_threadid_np(NULL,&tid);
    if (!safe_root(root) || !safe_word(nonce) || !safe_word(phase) ||
        (strcmp(phase,"pre") && strcmp(phase,"post"))) { errno=EINVAL; goto done; }
    snprintf(name,sizeof(name),"rpc_%s_%s.bin",nonce,phase);
    if (snprintf(path,sizeof(path),"%s/%s",root,name)>=(int)sizeof(path)) goto done;
    step="open"; file_fd=open(path,O_CREAT|O_EXCL|O_RDWR|O_NOFOLLOW,0600);
    if (file_fd<0) goto done;
    file_live=true;
    step="fstat"; if (fstat(file_fd,&st)) goto done;
    if (!S_ISREG(st.st_mode) || st.st_nlink!=1 || st.st_uid!=geteuid()) { errno=EINVAL; goto done; }
    step="write"; if (write(file_fd,data,sizeof(data))!=(ssize_t)sizeof(data)) goto done;
    step="fsync"; if (fsync(file_fd)) goto done;
    step="read";
    if (lseek(file_fd,0,SEEK_SET)<0 || read(file_fd,data,sizeof(data))!=(ssize_t)sizeof(data) || data[0]!=0x5a) goto done;
    step="mmap"; mapping=mmap(NULL,sizeof(data),PROT_READ,MAP_PRIVATE,file_fd,0);
    if (mapping==MAP_FAILED) goto done;
    for (size_t i=0;i<sizeof(data);i+=4096) sum+=((volatile unsigned char *)mapping)[i];
    if (sum!=16*0x5a) goto done;
    if (munmap(mapping,sizeof(data))) goto done;
    mapping=MAP_FAILED;
    /* Close before sockets can reuse its FD; the parser must follow that lifetime. */
    file_live=false;
    if (close(file_fd)) goto done;
    step="socket"; listener=socket(AF_INET,SOCK_STREAM,0); client=socket(AF_INET,SOCK_STREAM,0);
    if (listener<0 || client<0) goto done;
    struct sockaddr_in addr; memset(&addr,0,sizeof(addr));
    addr.sin_len=sizeof(addr); addr.sin_family=AF_INET;
    addr.sin_addr.s_addr=htonl(INADDR_LOOPBACK); addr.sin_port=0;
    step="bind"; if (bind(listener,(struct sockaddr *)&addr,sizeof(addr)) || listen(listener,1)) goto done;
    socklen_t size=sizeof(addr);
    if (getsockname(listener,(struct sockaddr *)&addr,&size) || addr.sin_addr.s_addr!=htonl(INADDR_LOOPBACK)) goto done;
    port=ntohs(addr.sin_port);
    struct timeval timeout={1,0}; int yes=1;
    setsockopt(client,SOL_SOCKET,SO_NOSIGPIPE,&yes,sizeof(yes));
    setsockopt(client,SOL_SOCKET,SO_RCVTIMEO,&timeout,sizeof(timeout));
    setsockopt(client,SOL_SOCKET,SO_SNDTIMEO,&timeout,sizeof(timeout));
    step="connect"; if (connect(client,(struct sockaddr *)&addr,sizeof(addr))) goto done;
    step="accept"; accepted=accept(listener,NULL,NULL); if (accepted<0) goto done;
    setsockopt(accepted,SOL_SOCKET,SO_NOSIGPIPE,&yes,sizeof(yes));
    setsockopt(accepted,SOL_SOCKET,SO_RCVTIMEO,&timeout,sizeof(timeout));
    setsockopt(accepted,SOL_SOCKET,SO_SNDTIMEO,&timeout,sizeof(timeout));
    char bytes[4];
    step="send-recv";
    if (send(client,"RIO!",4,0)!=4 || recv(accepted,bytes,4,MSG_WAITALL)!=4 || memcmp(bytes,"RIO!",4) ||
        send(accepted,"ACK!",4,0)!=4 || recv(client,bytes,4,MSG_WAITALL)!=4 || memcmp(bytes,"ACK!",4)) goto done;
    success=true; step="complete";
done:
    saved_errno=success?0:errno;
    if (mapping!=MAP_FAILED) munmap(mapping,sizeof(data));
    if (file_live) close(file_fd);
    if (client>=0) close(client);
    if (accepted>=0) close(accepted);
    if (listener>=0) close(listener);
    /* No evidence file/stdout: result stays in the process environment until buffered by GDScript. */
    snprintf(report,sizeof(report),
        "{\"ok\":%s,\"pid\":%d,\"main_tid\":%llu,\"phase\":\"%s\",\"file\":\"%s\",\"file_fd\":%d,"
        "\"socket_fds\":[%d,%d,%d],\"address\":\"127.0.0.1\",\"port\":%u,\"bytes\":65536,\"mmap_sum\":%u,\"step\":\"%s\",\"errno\":%d}",
        success?"true":"false",getpid(),(unsigned long long)tid,safe_word(phase)?phase:"invalid",name,file_fd,
        listener,client,accepted,port,sum,step,saved_errno);
    setenv("FT08_IO_CONTROL_RESULT",report,1);
    return 1;
}
