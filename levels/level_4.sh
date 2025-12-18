#!/bin/bash

#====================================================
# 第4关：配置侦探 - 学习 grep 过滤配置文件
# 情景：实习第四天，从配置文件中找出特定配置项
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level4_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX"
    cd "$SANDBOX"

    # 创建复杂的配置文件
    cat > app.conf << 'EOF'
# Application Configuration File
# Last updated: 2024-12-15

# Server Settings
server.port=8080
# server.host=localhost
server.host=0.0.0.0
server.timeout=30

# Database Configuration
# db.host=localhost
db.host=192.168.1.100
db.port=3306
db.username=admin
# Maximum connections
db.maxConnections=100
# db.maxIdle=10

# Cache Settings
cache.enabled=true
cache.ttl=300
# Maximum cache size in MB
cache.maxSize=512

# Logging
log.level=INFO
# log.level=DEBUG
log.file=/var/log/app.log
log.maxFileSize=10MB

# Security
security.enabled=true
security.tokenExpiry=3600

# Performance
# Maximum threads for processing
performance.maxThreads=50
performance.timeout=60
EOF

    cat > nginx.conf << 'EOF'
# Nginx Configuration
user nginx;
worker_processes auto;
# error_log /var/log/nginx/error.log;
error_log /var/log/nginx/error.log warn;

events {
    # worker_connections 1024;
    worker_connections 2048;
}

http {
    include mime.types;
    default_type application/octet-stream;

    # Log settings
    # access_log off;
    access_log /var/log/nginx/access.log;

    # Gzip Settings
    gzip on;
    # gzip_types text/plain;
    gzip_types text/plain text/css application/json;

    # Server block
    server {
        listen 80;
        # server_name localhost;
        server_name example.com;

        # Maximum upload size
        client_max_body_size 10M;

        location / {
            root /var/www/html;
            index index.html;
        }
    }
}
EOF

    cat > redis.conf << 'EOF'
# Redis Configuration
bind 127.0.0.1
port 6379
# timeout 0
timeout 300

# maxmemory <bytes>
maxmemory 2gb
maxmemory-policy allkeys-lru

# Save the DB on disk
# save 900 1
# save 300 10
save 60 1000

# Logging
loglevel notice
# logfile ""
logfile /var/log/redis/redis.log
EOF

    cat > system.properties << 'EOF'
# System Properties
app.name=MyApp
app.version=1.0.0

# Maximum values
max.retries=3
max.timeout=5000
max.connections=100

# Minimum values
min.pool.size=5
MIN.THREADS=2

# Other settings
enable.cache=true
ENABLE.LOGGING=true
EOF
}

# 清理环境
cleanup_sandbox() {
    cd "$GAME_DIR"
    rm -rf "$SANDBOX"
}

#====================================================
# 第一部分：场景引入
#====================================================
scene_intro() {
    show_level_header 4 "配置侦探"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 实习第四天 】                           ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 实习第四天，你已经掌握了不少命令行技巧。"
    echo -e "       ${GREEN}老王${NC}今天要教你如何从配置文件中快速定位配置项..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}今天有个紧急任务，运维组长说有几个服务配置需要排查。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}什么问题，师傅？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}最近服务器资源不足，需要检查各个配置文件中的${YELLOW}最大连接数${NC}设置。"
    echo -e "        但这些配置文件动不动就几百上千行，还有一大堆注释..."
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}一行一行看吗？那得看到什么时候..."
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}哈哈，当然不用！咱们有 ${CYAN}grep${NC} 这个神器！"
    echo -e "        它可以从文件里快速搜索你想要的内容，就像文本搜索引擎。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}听起来很强大！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}grep 的名字来自 ${YELLOW}g/re/p${NC}（globally search a regular expression and print）"
    echo -e "        意思是全局搜索正则表达式并打印。"
    echo -e "        它可以帮你快速找到配置、过滤注释、定位错误，是运维必备技能！"
    echo ""
    echo -ne "${CYAN}[按任意键开始学习]${NC}"
    read -rsn1
    echo ""
}

#====================================================
# 第二部分：手把手教学
#====================================================
teaching_phase() {
    clear
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 手把手教学 】                           ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}我先创建一个练习环境，里面有几个常见的配置文件。"
    echo ""

    setup_sandbox

    echo -e "        练习目录：${CYAN}$SANDBOX${NC}"
    echo -e "        包含 app.conf、nginx.conf、redis.conf、system.properties"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：查看配置文件 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：查看配置文件内容${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}先看看配置文件长什么样。用 ${CYAN}cat${NC} 查看 app.conf："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 cat app.conf${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"cat"* ]] && [[ "$user_cmd" == *"app.conf"* ]]; then
            echo -e "${GREEN}【老王】${NC}看到了吧？40多行的配置文件，注释和配置混在一起。"
            echo -e "        如果要找某个具体配置，逐行查看效率太低了。"
            echo ""
            break
        fi
    done

    echo -e "${WHITE}(输入 hint 可获取提示，可自由尝试其他命令)${NC}"
    echo ""
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：grep 基本用法 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：grep 基本用法 - 搜索关键词${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在我想找 app.conf 里所有包含 ${YELLOW}max${NC} 的配置。"
    echo -e "        用 ${CYAN}grep${NC} 命令，格式是："
    echo ""
    echo -e "        ${CYAN}grep \"关键词\" 文件名${NC}"
    echo ""
    echo -e "        来，试试搜索 max："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 grep \"max\" app.conf${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")

        if [[ "$clean_cmd" == *"grep"* ]] && [[ "$clean_cmd" == *"max"* ]] && [[ "$clean_cmd" == *"app.conf"* ]]; then
            echo -e "${GREEN}【老王】${NC}好！grep 找出了所有包含 ${YELLOW}max${NC} 的行。"
            echo -e "        但你看，连注释行（# 开头）也被找出来了。"
            echo -e "        而且大小写不同的 ${YELLOW}Maximum${NC} 没被匹配到。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：grep -i 忽略大小写 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：grep -i 忽略大小写${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}配置文件里的关键词可能有不同的大小写。"
    echo -e "        用 ${CYAN}-i${NC} 参数可以忽略大小写（ignore case）："
    echo ""
    echo -e "        ${CYAN}grep -i \"max\" app.conf${NC}"
    echo ""
    echo -e "        这样 max、Max、MAX、maximum 都能匹配到。试试吧："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 grep -i \"max\" app.conf${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")

        if [[ "$clean_cmd" == *"grep"* ]] && [[ "$clean_cmd" == *"-i"* ]] && [[ "$clean_cmd" == *"max"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}很好！${NC}现在 Maximum 开头的注释也被找出来了。"
            echo -e "        但注释行对我们来说是干扰信息，需要过滤掉。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：grep -n 显示行号 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：grep -n 显示行号${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}有时候我们需要知道配置项在文件的第几行，方便修改。"
    echo -e "        ${CYAN}-n${NC} 参数可以显示行号（line number）："
    echo ""
    echo -e "        ${CYAN}grep -n \"server\" nginx.conf${NC}"
    echo ""
    echo -e "        试试看："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 grep -n \"server\" nginx.conf${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")

        if [[ "$clean_cmd" == *"grep"* ]] && [[ "$clean_cmd" == *"-n"* ]] && [[ "$clean_cmd" == *"server"* ]]; then
            echo -e "${GREEN}【老王】${NC}看到每行前面的数字了吗？那就是行号。"
            echo -e "        比如 ${YELLOW}28:${NC} 表示这一行在文件的第 28 行。"
            echo -e "        这样如果要修改，就知道去哪一行了。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：grep -r 递归搜索 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：grep -r 递归搜索目录${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在我想找所有配置文件中包含 ${YELLOW}port${NC} 的配置。"
    echo -e "        一个一个文件搜索太麻烦了，用 ${CYAN}-r${NC} 可以递归搜索整个目录："
    echo ""
    echo -e "        ${CYAN}grep -r \"port\" .${NC}"
    echo ""
    echo -e "        ${WHITE}.${NC} 表示当前目录，${CYAN}-r${NC} 表示递归（recursive）搜索所有文件。"
    echo -e "        试试看："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 grep -r \"port\" .${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")

        if [[ "$clean_cmd" == *"grep"* ]] && [[ "$clean_cmd" == *"-r"* ]] && [[ "$clean_cmd" == *"port"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}漂亮！${NC}grep 自动搜索了当前目录下的所有文件。"
            echo -e "        每行前面还显示了文件名，告诉你这个配置在哪个文件里。"
            echo -e "        格式是：${YELLOW}文件名:匹配的内容${NC}"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第六步：grep -v 排除注释 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第六步：grep -v 反向匹配，排除注释${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}回到之前的问题：怎么过滤掉注释行？"
    echo -e "        用 ${CYAN}-v${NC} 参数可以实现反向匹配（invert match），排除匹配的行。"
    echo ""
    echo -e "        配置文件的注释通常以 ${YELLOW}#${NC} 开头，我们可以用管道组合："
    echo ""
    echo -e "        ${CYAN}grep -i \"max\" app.conf | grep -v \"^#\"${NC}"
    echo ""
    echo -e "        ${WHITE}^#${NC} 表示以 # 开头的行，${CYAN}-v${NC} 表示排除这些行。"
    echo -e "        试试看："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 grep -i \"max\" app.conf | grep -v \"^#\"${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")

        if [[ "$clean_cmd" == *"grep"* ]] && [[ "$clean_cmd" == *"max"* ]] && [[ "$clean_cmd" == *"grep"* ]] && [[ "$clean_cmd" == *"-v"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}完美！${NC}现在只显示实际的配置项，注释都被过滤掉了！"
            echo -e "        这就是运维日常工作中最常用的技巧之一。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第七步：grep -A/-B/-C 显示上下文 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第七步：grep -A/-B/-C 显示上下文${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}有时候我们需要看配置项的上下文，了解相关的配置。"
    echo -e "        ${CYAN}-A${NC} (after) ：显示匹配行及其后面 N 行"
    echo -e "        ${CYAN}-B${NC} (before)：显示匹配行及其前面 N 行"
    echo -e "        ${CYAN}-C${NC} (context)：显示匹配行及其前后各 N 行"
    echo ""
    echo -e "        试试看 redis.conf 中 maxmemory 的上下文："
    echo ""
    echo -e "        ${CYAN}grep -A 2 \"maxmemory\" redis.conf${NC}"
    echo ""
    echo -e "        这会显示匹配行以及后面 2 行："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 grep -A 2 \"maxmemory\" redis.conf${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")

        if [[ "$clean_cmd" == *"grep"* ]] && [[ "$clean_cmd" == *"-A"* ]] && [[ "$clean_cmd" == *"maxmemory"* ]]; then
            echo -e "${GREEN}【老王】${NC}看到了吧？不仅显示了 maxmemory 配置，"
            echo -e "        还显示了它后面的相关配置，方便我们理解完整的上下文。"
            echo -e "        ${YELLOW}--${NC} 是分隔符，用于分隔不同的匹配组。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键进入知识总结...${NC}"
    read -r
}

#====================================================
# 第三部分：知识总结
#====================================================
knowledge_summary() {
    clear
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 知识总结 】                             ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}来，我帮你总结一下 grep 的常用技巧："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}核心命令：${NC}grep [选项] \"关键词\" 文件名                      ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【常用参数】${NC}"
    echo ""
    echo -e "  ${CYAN}-i${NC}           忽略大小写 (ignore case)"
    echo -e "               ${WHITE}例：grep -i \"max\" file${NC}  匹配 max、Max、MAX"
    echo ""
    echo -e "  ${CYAN}-n${NC}           显示行号 (line number)"
    echo -e "               ${WHITE}例：grep -n \"error\" log${NC}  显示错误所在行号"
    echo ""
    echo -e "  ${CYAN}-v${NC}           反向匹配，排除匹配的行 (invert)"
    echo -e "               ${WHITE}例：grep -v \"^#\" file${NC}  排除注释行"
    echo ""
    echo -e "  ${CYAN}-r${NC}           递归搜索目录 (recursive)"
    echo -e "               ${WHITE}例：grep -r \"port\" .${NC}  搜索当前目录所有文件"
    echo ""
    echo -e "  ${CYAN}-A N${NC}         显示匹配行及后 N 行 (after)"
    echo -e "  ${CYAN}-B N${NC}         显示匹配行及前 N 行 (before)"
    echo -e "  ${CYAN}-C N${NC}         显示匹配行及前后 N 行 (context)"
    echo -e "               ${WHITE}例：grep -C 3 \"error\" log${NC}  显示错误前后3行"
    echo ""

    echo -e "${YELLOW}【正则表达式基础】${NC}"
    echo ""
    echo -e "  ${CYAN}^${NC}            行首"
    echo -e "               ${WHITE}例：grep \"^server\" file${NC}  匹配以 server 开头的行"
    echo ""
    echo -e "  ${CYAN}\$${NC}            行尾"
    echo -e "               ${WHITE}例：grep \"error\$\" log${NC}  匹配以 error 结尾的行"
    echo ""
    echo -e "  ${CYAN}.${NC}            任意单个字符"
    echo -e "               ${WHITE}例：grep \"err.r\" log${NC}  匹配 error、err0r 等"
    echo ""

    echo -e "${YELLOW}【实用组合】${NC}"
    echo ""
    echo -e "  ${WHITE}过滤注释${NC}"
    echo -e "  ${CYAN}grep \"keyword\" file | grep -v \"^#\"${NC}"
    echo ""
    echo -e "  ${WHITE}递归搜索并显示行号${NC}"
    echo -e "  ${CYAN}grep -rn \"error\" /var/log/${NC}"
    echo ""
    echo -e "  ${WHITE}忽略大小写，排除注释，显示行号${NC}"
    echo -e "  ${CYAN}grep -in \"max\" file | grep -v \"^#\"${NC}"
    echo ""

    echo -e "${YELLOW}【使用场景】${NC}"
    echo ""
    echo -e "  • 查找配置文件中的特定配置项"
    echo -e "  • 从日志文件中筛选错误或警告信息"
    echo -e "  • 在多个文件中搜索关键词"
    echo -e "  • 过滤掉注释，只看有效配置"
    echo ""

    echo -ne "${CYAN}按回车键进入综合练习...${NC}"
    read -r
}

#====================================================
# 第四部分：综合练习（8道题）
#====================================================
practice_quiz() {
    clear
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 综合练习 】                             ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}好，现在测试一下你的掌握程度。"
    echo -e "        一共 8 道题，答对 6 道以上就算过关！"
    echo ""

    echo -ne "${CYAN}按回车键开始答题...${NC}"
    read -r

    local score=0
    local total=8

    # 题目1
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 1 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}grep -i${NC} 参数的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 显示行号"
    echo -e "  ${GREEN}[B]${NC} 忽略大小写"
    echo -e "  ${GREEN}[C]${NC} 反向匹配"
    echo -e "  ${GREEN}[D]${NC} 递归搜索"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -i (ignore case) 忽略大小写，可以匹配不同大小写的关键词"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}grep -v \"^#\"${NC} 的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 只显示以 # 开头的行"
    echo -e "  ${GREEN}[B]${NC} 删除所有 # 字符"
    echo -e "  ${GREEN}[C]${NC} 排除以 # 开头的行"
    echo -e "  ${GREEN}[D]${NC} 在行首添加 #"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   -v 是反向匹配，排除匹配的行；^# 表示以 # 开头"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "正则表达式中 ${CYAN}^${NC} 符号表示什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 行首/字符串开头"
    echo -e "  ${GREEN}[B]${NC} 行尾/字符串结尾"
    echo -e "  ${GREEN}[C]${NC} 任意字符"
    echo -e "  ${GREEN}[D]${NC} 转义字符"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "A" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 A${NC}"
        echo -e "   ^ 表示行首，\$ 表示行尾"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}grep -n${NC} 参数的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 显示匹配的行数"
    echo -e "  ${GREEN}[B]${NC} 显示行号"
    echo -e "  ${GREEN}[C]${NC} 只显示文件名"
    echo -e "  ${GREEN}[D]${NC} 反向匹配"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -n (line number) 在结果中显示行号"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}grep -r${NC} 参数的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 显示行号"
    echo -e "  ${GREEN}[B]${NC} 递归搜索目录"
    echo -e "  ${GREEN}[C]${NC} 只搜索常规文件"
    echo -e "  ${GREEN}[D]${NC} 反向匹配"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -r (recursive) 递归搜索目录下的所有文件"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}grep -A 3${NC} 的含义是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 显示匹配行及其前 3 行"
    echo -e "  ${GREEN}[B]${NC} 显示匹配行及其后 3 行"
    echo -e "  ${GREEN}[C]${NC} 显示匹配行及其前后各 3 行"
    echo -e "  ${GREEN}[D]${NC} 最多显示 3 个匹配结果"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -A (after) 显示匹配行及其后面的行"
        echo -e "   -B (before) 是显示前面的行，-C (context) 是前后都显示"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要在 config.txt 中搜索包含 ${YELLOW}port${NC} 的行，并显示行号，应该用什么命令？"
    echo ""
    echo -e "格式：grep _____ \"port\" config.txt"
    echo ""
    echo -ne "请填写空格处的参数: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "-n" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 grep -n \"port\" config.txt${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 -n${NC}"
        echo -e "   -n 参数用于显示行号"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出完整命令："
    echo -e "在 system.properties 中搜索包含 ${YELLOW}max${NC} 的配置，忽略大小写，并排除注释行"
    echo ""
    echo -e "提示：需要用管道组合多个 grep 命令"
    echo ""
    echo -ne "请输入完整命令: "
    read -r ans

    clean_ans=$(echo "$ans" | tr -d '"' | tr -d "'" | tr -s ' ')

    if [[ "$clean_ans" == *"grep"* ]] && [[ "$clean_ans" == *"-i"* ]] && [[ "$clean_ans" == *"max"* ]] && [[ "$clean_ans" == *"system.properties"* ]] && [[ "$clean_ans" == *"-v"* ]] && [[ "$clean_ans" == *"#"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$ans" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：grep -i \"max\" system.properties | grep -v \"^#\""
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        grep -i "max" system.properties | grep -v "^#"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车查看成绩...${NC}"
    read -r

    # 显示成绩
    clear
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 练习成绩 】                             ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "        答对题数：${YELLOW}$score${NC} / $total"
    echo ""

    if [[ $score -ge 6 ]]; then
        echo -e "${GREEN}╔═══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}║     恭喜过关！你已经掌握了 grep 过滤配置文件的技巧！     ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}很好！grep 是运维的基本功，你已经入门了。"
        echo -e "        明天教你更多实用技巧！"
        echo ""
        cleanup_sandbox
        echo -ne "${CYAN}按回车键返回...${NC}"
        read -r
        return 0
    else
        echo -e "${YELLOW}╔═══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${YELLOW}║                                                           ║${NC}"
        echo -e "${YELLOW}║     还需要再练习一下，建议重新学习本关卡                 ║${NC}"
        echo -e "${YELLOW}║                                                           ║${NC}"
        echo -e "${YELLOW}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}grep 的参数确实需要多练习才能记住。要不要再来一遍？"
        echo ""
        echo -e "  ${GREEN}[1]${NC} 重新学习本关"
        echo -e "  ${GREEN}[2]${NC} 返回主菜单"
        echo ""
        echo -ne "请选择: "
        read -r choice

        cleanup_sandbox

        if [[ "$choice" == "1" ]]; then
            exec "$0"
        fi
        return 1
    fi
}

#====================================================
# 主流程
#====================================================
main() {
    scene_intro
    teaching_phase
    knowledge_summary
    practice_quiz
}

main
