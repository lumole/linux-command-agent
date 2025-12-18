#!/bin/bash

#====================================================
# 第13关：端口猎人 - 学习查看端口占用
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level13_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX"
    cd "$SANDBOX"

    # 启动一个简单的 Python HTTP 服务器在 8080 端口用于演示
    # 注：这是演示环境，实际练习不需要真实占用端口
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
    show_level_header 13 "端口猎人"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 部署遇难题 】                           ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 你已经在公司实习一段时间了，今天要部署一个新服务。"
    echo -e "       师傅${GREEN}老王${NC}正在指导你部署应用..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}小伙子，今天教你部署一个 Web 服务。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}好的师傅！需要在哪个端口启动？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}就用常规的 ${YELLOW}8080${NC} 端口吧。你先试试启动。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}好的！"
    echo ""
    echo -e "        ${WHITE}(几秒钟后...)${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}师傅，启动失败了！提示说："
    echo -e "        ${RED}Error: Address already in use (port 8080)${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}哦，端口被占用了。这个问题很常见。"
    echo -e "        你知道怎么查看是什么程序占用了这个端口吗？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}这个...不太清楚..."
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}没事，这是运维必备技能！我教你两个实用方法："
    echo -e "        ${YELLOW}lsof${NC} 和 ${YELLOW}netstat${NC}。"
    echo -e "        学会了以后，端口占用问题分分钟搞定！"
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

    echo -e "${GREEN}【老王】${NC}我先给你创建一个练习环境。"
    echo ""

    setup_sandbox

    echo -e "        练习目录：${CYAN}$SANDBOX${NC}"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：认识 lsof 命令 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：使用 lsof 查看端口占用${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}第一个方法是用 ${CYAN}lsof${NC} 命令。"
    echo ""
    echo -e "        ${WHITE}lsof${NC} 的全称是 ${WHITE}\"List Open Files\"${NC}，列出打开的文件。"
    echo -e "        在 Linux 中，一切皆文件，网络端口也不例外。"
    echo ""
    echo -e "        查看端口占用的语法："
    echo ""
    echo -e "        ${CYAN}lsof -i :端口号${NC}"
    echo ""
    echo -e "        其中 ${CYAN}-i${NC} 参数表示查看网络连接。"
    echo ""
    echo -e "        比如查看 8080 端口："
    echo ""
    echo -e "        ${CYAN}lsof -i :8080${NC}"
    echo ""
    echo -e "        你试试看！如果端口没被占用，不会有输出。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        # 空命令跳过
        [[ -z "$user_cmd" ]] && continue

        # 提示命令
        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 lsof -i :8080${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        # 检查是否完成目标
        if [[ "$user_cmd" =~ lsof.*:8080 ]] || [[ "$user_cmd" =~ lsof.*8080 ]]; then
            echo -e "${GREEN}【老王】${NC}很好！如果端口被占用，你会看到类似这样的输出："
            echo ""
            echo -e "${WHITE}COMMAND   PID  USER   FD   TYPE DEVICE SIZE/OFF NODE NAME${NC}"
            echo -e "${WHITE}java     1234  app    55u  IPv6  12345      0t0  TCP *:8080 (LISTEN)${NC}"
            echo ""
            echo -e "        其中最重要的是："
            echo -e "        • ${YELLOW}COMMAND${NC} - 进程名称（这里是 java）"
            echo -e "        • ${YELLOW}PID${NC} - 进程 ID（1234）"
            echo -e "        • ${YELLOW}USER${NC} - 运行用户（app）"
            echo ""
            break
        fi
    done

    echo -e "${WHITE}(输入 hint 可获取提示，可自由尝试其他命令)${NC}"
    echo ""
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：认识 netstat 命令 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：使用 netstat 查看端口占用${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}第二个方法是用 ${CYAN}netstat${NC} 命令配合 ${CYAN}grep${NC}。"
    echo ""
    echo -e "        ${WHITE}netstat${NC} 是网络统计工具，可以显示网络连接、路由表等信息。"
    echo ""
    echo -e "        常用参数组合："
    echo ""
    echo -e "        ${CYAN}netstat -an | grep 端口号${NC}"
    echo ""
    echo -e "        参数说明："
    echo -e "        • ${CYAN}-a${NC}  显示所有连接和监听端口"
    echo -e "        • ${CYAN}-n${NC}  以数字形式显示地址和端口"
    echo ""
    echo -e "        如果要显示进程信息，可以加 ${CYAN}-p${NC} 参数："
    echo ""
    echo -e "        ${CYAN}netstat -tunlp | grep 8080${NC}"
    echo ""
    echo -e "        参数说明："
    echo -e "        • ${CYAN}-t${NC}  TCP 连接"
    echo -e "        • ${CYAN}-u${NC}  UDP 连接"
    echo -e "        • ${CYAN}-n${NC}  数字形式"
    echo -e "        • ${CYAN}-l${NC}  只显示监听 (LISTEN) 状态"
    echo -e "        • ${CYAN}-p${NC}  显示进程 ID 和名称"
    echo ""
    echo -e "        你试试用 netstat 查看 8080 端口！"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 netstat -an | grep 8080${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        # 去除引号差异，统一比较
        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")

        if [[ "$clean_cmd" == *"netstat"* ]] && [[ "$clean_cmd" == *"8080"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}不错！${NC}如果端口被占用，你会看到类似这样的输出："
            echo ""
            echo -e "${WHITE}tcp6  0  0 :::8080   :::*   LISTEN   1234/java${NC}"
            echo ""
            echo -e "        从这里可以看出："
            echo -e "        • 协议类型：tcp6"
            echo -e "        • 端口：8080"
            echo -e "        • 状态：LISTEN（监听中）"
            echo -e "        • 进程：1234/java"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：查看所有监听端口 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：查看所有监听端口${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}有时候我们想看看系统上所有正在监听的端口。"
    echo ""
    echo -e "        可以用这个命令："
    echo ""
    echo -e "        ${CYAN}netstat -tunl${NC}"
    echo ""
    echo -e "        或者用更现代的 ${CYAN}ss${NC} 命令："
    echo ""
    echo -e "        ${CYAN}ss -tunl${NC}"
    echo ""
    echo -e "        ${WHITE}ss${NC} 是 ${WHITE}socket statistics${NC} 的缩写，"
    echo -e "        它是 netstat 的现代替代品，速度更快。"
    echo ""
    echo -e "        你试试看！"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 netstat -tunl 或 ss -tunl${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果（前10行）：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd 2>&1 | head -10"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" =~ netstat.*-.*t.*u.*n.*l ]] || [[ "$user_cmd" =~ ss.*-.*t.*u.*n.*l ]]; then
            echo -e "${GREEN}【老王】${NC}很好！这样就能看到系统上所有监听的端口了。"
            echo -e "        这在排查问题时非常有用。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：如何处理端口占用 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：如何处理端口占用${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}找到占用端口的进程后，有两个解决方案："
    echo ""

    echo -e "${BLUE}【 你 】${NC}是不是直接杀掉进程？"
    echo ""

    echo -e "${GREEN}【老王】${NC}${YELLOW}慢着！${NC}不要着急动手。要分情况处理："
    echo ""
    echo -e "        ${WHITE}方案1：停止占用端口的进程${NC}"
    echo -e "        如果那个进程不需要了，可以停止它："
    echo ""
    echo -e "        ${CYAN}kill PID${NC}        # 温和地终止进程"
    echo -e "        ${CYAN}kill -9 PID${NC}     # 强制终止进程（慎用）"
    echo ""
    echo -e "        ${WHITE}方案2：更换端口${NC}"
    echo -e "        如果那个进程需要继续运行，就换个端口部署你的应用。"
    echo -e "        比如用 8081、8082 等端口。"
    echo ""
    echo -e "        ${YELLOW}⚠️ 重要提醒：${NC}"
    echo -e "        • 在生产环境，务必确认进程可以停止再操作"
    echo -e "        • 不要随便 kill 不熟悉的进程"
    echo -e "        • 可以用 ${CYAN}ps -p PID${NC} 查看进程详情"
    echo ""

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

    echo -e "${GREEN}【老王】${NC}来，我帮你总结一下端口查看的知识点："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}核心命令：${NC}lsof -i :端口  或  netstat -an | grep 端口   ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【方法一：lsof】${NC}"
    echo ""
    echo -e "  ${CYAN}lsof -i :8080${NC}        查看 8080 端口占用情况"
    echo -e "  ${CYAN}lsof -i :80${NC}          查看 80 端口占用情况"
    echo ""
    echo -e "  ${WHITE}输出关键信息：${NC}"
    echo -e "  • COMMAND - 进程名称"
    echo -e "  • PID     - 进程 ID"
    echo -e "  • USER    - 运行用户"
    echo -e "  • NAME    - 端口和状态"
    echo ""

    echo -e "${YELLOW}【方法二：netstat】${NC}"
    echo ""
    echo -e "  ${CYAN}netstat -an | grep 8080${NC}     快速查看端口"
    echo -e "  ${CYAN}netstat -tunlp | grep 8080${NC}  详细信息（含进程）"
    echo -e "  ${CYAN}netstat -tunl${NC}               查看所有监听端口"
    echo ""
    echo -e "  ${WHITE}参数说明：${NC}"
    echo -e "  • ${CYAN}-t${NC}  TCP 连接"
    echo -e "  • ${CYAN}-u${NC}  UDP 连接"
    echo -e "  • ${CYAN}-n${NC}  数字形式显示"
    echo -e "  • ${CYAN}-l${NC}  只显示监听状态"
    echo -e "  • ${CYAN}-p${NC}  显示进程信息"
    echo ""

    echo -e "${YELLOW}【方法三：ss（推荐）】${NC}"
    echo ""
    echo -e "  ${CYAN}ss -tunlp | grep 8080${NC}       查看指定端口"
    echo -e "  ${CYAN}ss -tunl${NC}                    查看所有监听端口"
    echo -e "  ${CYAN}ss -s${NC}                       连接统计摘要"
    echo ""
    echo -e "  ${WHITE}ss 的优势：速度更快，是 netstat 的现代替代${NC}"
    echo ""

    echo -e "${YELLOW}【处理端口占用】${NC}"
    echo ""
    echo -e "  ${WHITE}1. 查找占用进程${NC}"
    echo -e "     lsof -i :端口  或  netstat -tunlp | grep 端口"
    echo ""
    echo -e "  ${WHITE}2. 确认进程信息${NC}"
    echo -e "     ps -p PID"
    echo ""
    echo -e "  ${WHITE}3. 决定处理方案${NC}"
    echo -e "     • 停止进程：kill PID  或  kill -9 PID"
    echo -e "     • 更换端口：使用其他端口部署"
    echo ""

    echo -e "${YELLOW}【常见端口速查】${NC}"
    echo ""
    echo -e "  22   - SSH          80   - HTTP         443  - HTTPS"
    echo -e "  3306 - MySQL        5432 - PostgreSQL   6379 - Redis"
    echo -e "  8080 - Web服务      9200 - Elasticsearch"
    echo ""

    echo -e "${YELLOW}【安全提醒】${NC}"
    echo ""
    echo -e "  ${RED}⚠️  不要随便 kill 不熟悉的进程！${NC}"
    echo -e "  ${RED}⚠️  生产环境操作要格外小心！${NC}"
    echo -e "  ${RED}⚠️  某些命令需要 root 权限才能看到完整信息${NC}"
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

    echo -e "${GREEN}【老王】${NC}好，现在考考你，看看掌握得怎么样。"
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
    echo -e "查看 8080 端口是否被占用，应该用哪个命令？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} ls -i :8080"
    echo -e "  ${GREEN}[B]${NC} lsof -i :8080"
    echo -e "  ${GREEN}[C]${NC} grep -i :8080"
    echo -e "  ${GREEN}[D]${NC} ps -i :8080"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   lsof -i :端口 是查看端口占用的标准命令"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}lsof -i :8080${NC} 输出中，哪个字段表示进程 ID？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} COMMAND"
    echo -e "  ${GREEN}[B]${NC} PID"
    echo -e "  ${GREEN}[C]${NC} USER"
    echo -e "  ${GREEN}[D]${NC} NAME"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   PID 字段显示进程 ID"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}netstat -tunlp${NC} 中，-l 参数的含义是？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 显示长格式"
    echo -e "  ${GREEN}[B]${NC} 只显示监听 (LISTEN) 状态"
    echo -e "  ${GREEN}[C]${NC} 显示日志"
    echo -e "  ${GREEN}[D]${NC} 显示本地连接"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -l 表示只显示处于监听 (LISTEN) 状态的端口"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}ss${NC} 命令相比 ${CYAN}netstat${NC} 的主要优势是？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 功能更多"
    echo -e "  ${GREEN}[B]${NC} 更安全"
    echo -e "  ${GREEN}[C]${NC} 速度更快"
    echo -e "  ${GREEN}[D]${NC} 更容易使用"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   ss 是 netstat 的现代替代品，执行速度更快"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "发现 8080 端口被占用后，应该先做什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 立即 kill -9 进程"
    echo -e "  ${GREEN}[B]${NC} 重启服务器"
    echo -e "  ${GREEN}[C]${NC} 确认进程信息，判断是否可以停止"
    echo -e "  ${GREEN}[D]${NC} 更换操作系统"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   不要随便 kill 进程，要先确认进程的作用和重要性"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "查看所有监听端口，应该用什么命令？"
    echo ""
    echo -e "提示：netstat -____"
    echo ""
    echo -ne "请填写空格处的参数（例如：tunl）: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]' | tr -d '-' | tr -d ' ')
    # 接受多种顺序
    if [[ "$ans_lower" =~ t.*u.*n.*l ]] || [[ "$ans_lower" =~ t.*u.*l.*n ]] || [[ "$ans_lower" =~ u.*t.*n.*l ]] || [[ "$ans_lower" =~ u.*t.*l.*n ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 netstat -tunl${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 tunl（-t TCP, -u UDP, -n 数字, -l 监听）${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "使用 netstat 查看 3306 端口的占用情况，应该用什么命令？"
    echo ""
    echo -e "netstat -an | ______ 3306"
    echo ""
    echo -ne "请填写空格处的命令: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "grep" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 netstat -an | grep 3306${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 grep${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出完整命令：使用 lsof 查看 80 端口的占用情况"
    echo ""
    echo -e "格式：lsof -i :端口号"
    echo ""
    echo -ne "请输入完整命令: "
    read -r ans

    clean_ans=$(echo "$ans" | tr -d '"' | tr -d "'" | tr -s ' ')

    if [[ "$clean_ans" =~ lsof.*-i.*:80 ]] || [[ "$clean_ans" =~ lsof.*-i.*80 ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：lsof -i :80"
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
        echo -e "${GREEN}║      恭喜过关！你已经掌握了端口查看技巧！                ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}很好！以后遇到端口占用问题，你就知道怎么排查了。"
        echo -e "        记住：lsof 和 netstat，两个都要会用！"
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
        echo -e "${GREEN}【老王】${NC}没关系，多练几次就熟悉了。要不要再来一遍？"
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
