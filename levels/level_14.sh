#!/bin/bash

#====================================================
# 第14关：网络监视器 - 学习 watch 实时监控
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level14_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX"
    cd "$SANDBOX"

    # 创建模拟日志文件用于练习
    echo "app.log" > app.log
    echo "server.log" > server.log
    for i in {1..5}; do
        echo "连接 $i" >> connections.txt
    done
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
    show_level_header 14 "网络监视器"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 服务器告警 】                           ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 凌晨三点，你正在值班，突然收到服务器告警。"
    echo -e "       师傅${GREEN}老王${NC}也被叫醒了，他打着哈欠来到机房..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}小伙子，又是你值班啊？服务器出什么问题了？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}师傅，网络连接数一直在波动，怀疑有异常连接！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}网络问题最麻烦了，要实时盯着才能抓到异常。"
    echo -e "        你不会一直手动刷新吧？那得累死。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}对啊，我刚才一直在敲命令，手都敲酸了..."
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}哈哈，有个神器叫 ${YELLOW}watch${NC}，可以自动刷新命令。"
    echo -e "        让它帮你盯着，你就可以喝口咖啡了。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}还有这种好东西？快教教我！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}来吧，我教你怎么用 ${YELLOW}watch${NC} 实时监控各种信息。"
    echo -e "        这可是运维的看家本领！"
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

    #----- 第一步：了解 watch 基本用法 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：认识 watch 命令${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}${CYAN}watch${NC} 就像一个监视器，能定时执行命令并显示结果。"
    echo ""
    echo -e "        基本语法：${CYAN}watch -n <秒数> \"<命令>\"${NC}"
    echo ""
    echo -e "        ${YELLOW}-n <秒数>${NC} 表示每隔几秒执行一次"
    echo -e "        命令要用引号包起来"
    echo ""
    echo -e "        比如每 2 秒查看一次当前时间："
    echo -e "        ${CYAN}watch -n 2 \"date\"${NC}"
    echo ""
    echo -e "        按 ${YELLOW}Ctrl+C${NC} 可以退出 watch"
    echo ""

    echo -e "${WHITE}(输入 hint 可获取提示，可自由尝试其他命令)${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        # 空命令跳过
        [[ -z "$user_cmd" ]] && continue

        # 提示命令
        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：先用 ls 看看当前目录有什么文件${NC}"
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
        if [[ "$user_cmd" == "ls" ]]; then
            echo -e "${GREEN}【老王】${NC}好，看到这些文件了吧。"
            echo -e "        现在我们来学习用 watch 实时监控它们。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：watch 监控文件变化 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：用 watch 实时监控文件${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在试试每 1 秒执行一次 ls 命令。"
    echo ""
    echo -e "        正常情况下，你需要输入："
    echo -e "        ${CYAN}watch -n 1 \"ls -l\"${NC}"
    echo ""
    echo -e "        但是在这个练习环境里，watch 会一直占用屏幕，"
    echo -e "        所以我们先了解它的工作原理。"
    echo ""
    echo -e "        ${WHITE}watch 的核心参数：${NC}"
    echo -e "        ${YELLOW}-n 1${NC}     每 1 秒刷新一次"
    echo -e "        ${YELLOW}-n 2${NC}     每 2 秒刷新一次（默认）"
    echo -e "        ${YELLOW}-n 5${NC}     每 5 秒刷新一次"
    echo ""
    echo -e "        ${WHITE}其他常用参数：${NC}"
    echo -e "        ${YELLOW}-d${NC}       高亮显示变化的部分"
    echo -e "        ${YELLOW}-t${NC}       不显示标题栏"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：试试 date 命令查看当前时间${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == "date" || "$user_cmd" == *"ls"* ]]; then
            echo -e "${GREEN}【老王】${NC}很好！如果加上 watch，这个命令就会不停地刷新。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：监控文件行数 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：监控文件行数变化${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在我教你一个实用技巧：监控日志文件的行数。"
    echo ""
    echo -e "        比如监控 app.log 的行数变化："
    echo -e "        ${CYAN}watch -n 1 \"wc -l app.log\"${NC}"
    echo ""
    echo -e "        ${WHITE}wc -l${NC} 命令用来统计文件行数"
    echo ""
    echo -e "        试试用 ${CYAN}wc -l connections.txt${NC} 看看有多少行"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：wc -l connections.txt${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"wc -l"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}正确！${NC}现在你知道文件有几行了。"
            echo -e "        用 watch 包装这个命令，就能实时监控行数增长。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：网络监控场景 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：watch 在网络监控中的应用${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}回到你刚才的问题：监控网络连接。"
    echo ""
    echo -e "        在真实环境中，可以这样监控 ESTABLISHED 状态的连接："
    echo ""
    echo -e "        ${CYAN}watch -n 1 \"lsof -i | grep ESTABLISHED\"${NC}"
    echo ""
    echo -e "        或者监控连接数量："
    echo ""
    echo -e "        ${CYAN}watch -n 1 \"netstat -an | grep ESTABLISHED | wc -l\"${NC}"
    echo ""
    echo -e "        ${WHITE}这个命令的含义：${NC}"
    echo -e "        • ${CYAN}netstat -an${NC}     显示所有网络连接"
    echo -e "        • ${CYAN}grep ESTABLISHED${NC} 过滤出已建立的连接"
    echo -e "        • ${CYAN}wc -l${NC}           统计行数"
    echo ""
    echo -e "        每秒自动刷新，你就能看到连接数的变化趋势！"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：其他监控场景 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：watch 的更多用法${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}watch 可不只是监控网络，它能监控任何命令的输出！"
    echo ""
    echo -e "        ${WHITE}常见监控场景：${NC}"
    echo ""
    echo -e "        ${YELLOW}1. 监控磁盘空间${NC}"
    echo -e "        ${CYAN}watch -n 5 \"df -h\"${NC}"
    echo ""
    echo -e "        ${YELLOW}2. 监控内存使用${NC}"
    echo -e "        ${CYAN}watch -n 1 \"free -h\"${NC}"
    echo ""
    echo -e "        ${YELLOW}3. 监控进程${NC}"
    echo -e "        ${CYAN}watch -n 2 \"ps aux | head -10\"${NC}"
    echo ""
    echo -e "        ${YELLOW}4. 监控 CPU 负载${NC}"
    echo -e "        ${CYAN}watch -n 1 \"uptime\"${NC}"
    echo ""
    echo -e "        ${YELLOW}5. 高亮显示变化${NC}"
    echo -e "        ${CYAN}watch -d -n 1 \"netstat -nat | head -20\"${NC}"
    echo ""
    echo -e "        试试用 ${CYAN}uptime${NC} 查看系统负载"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 uptime 查看系统运行时间和负载${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == "uptime" || "$user_cmd" == "free"* || "$user_cmd" == "df"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}好！${NC}用 watch 包装这些命令，就能实时监控了。"
            echo -e "        这就是 watch 的强大之处！"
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

    echo -e "${GREEN}【老王】${NC}来，我帮你总结一下 watch 命令的核心知识："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}核心命令：${NC}watch -n <秒数> \"<命令>\"                       ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【命令分解】${NC}"
    echo ""
    echo -e "  ${CYAN}watch${NC}        实时监控命令"
    echo -e "  ${CYAN}-n <秒数>${NC}    设置刷新间隔"
    echo -e "  ${CYAN}-d${NC}           高亮显示变化"
    echo -e "  ${CYAN}-t${NC}           不显示标题栏"
    echo -e "  ${CYAN}Ctrl+C${NC}       退出监控"
    echo ""

    echo -e "${YELLOW}【网络监控场景】${NC}"
    echo ""
    echo -e "  • 监控 ESTABLISHED 连接"
    echo -e "    ${CYAN}watch -n 1 \"lsof -i | grep ESTABLISHED\"${NC}"
    echo ""
    echo -e "  • 监控连接数量"
    echo -e "    ${CYAN}watch -n 1 \"netstat -an | grep ESTABLISHED | wc -l\"${NC}"
    echo ""
    echo -e "  • 监控 SSH 连接"
    echo -e "    ${CYAN}watch -n 1 \"netstat -an | grep :22 | grep ESTABLISHED\"${NC}"
    echo ""

    echo -e "${YELLOW}【其他监控场景】${NC}"
    echo ""
    echo -e "  • 磁盘空间：${CYAN}watch -n 5 \"df -h\"${NC}"
    echo -e "  • 内存使用：${CYAN}watch -n 1 \"free -h\"${NC}"
    echo -e "  • 进程状态：${CYAN}watch -n 2 \"ps aux | head -10\"${NC}"
    echo -e "  • CPU 负载：${CYAN}watch -n 1 \"uptime\"${NC}"
    echo -e "  • 日志行数：${CYAN}watch -n 1 \"wc -l /var/log/app.log\"${NC}"
    echo ""

    echo -e "${YELLOW}【使用技巧】${NC}"
    echo ""
    echo -e "  ${GREEN}✓${NC} 命令包含管道时，必须用引号包裹"
    echo -e "  ${GREEN}✓${NC} 使用 -d 参数可以高亮变化部分"
    echo -e "  ${GREEN}✓${NC} 刷新间隔不宜太短，避免系统负载过高"
    echo -e "  ${GREEN}✓${NC} 配合 grep、wc 等命令过滤和统计信息"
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
    echo -e "watch 命令的主要作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 查看文件内容"
    echo -e "  ${GREEN}[B]${NC} 周期性执行命令并显示结果"
    echo -e "  ${GREEN}[C]${NC} 监控用户登录"
    echo -e "  ${GREEN}[D]${NC} 查看进程"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   watch 可以周期性执行命令并实时显示结果"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}watch -n 1${NC} 中的 ${CYAN}-n 1${NC} 表示什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 显示 1 行输出"
    echo -e "  ${GREEN}[B]${NC} 每 1 秒刷新一次"
    echo -e "  ${GREEN}[C]${NC} 运行 1 次"
    echo -e "  ${GREEN}[D]${NC} 显示最近 1 分钟"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -n 指定刷新间隔，单位是秒"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}watch -d${NC} 中的 ${CYAN}-d${NC} 参数的作用是？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 调试模式"
    echo -e "  ${GREEN}[B]${NC} 删除模式"
    echo -e "  ${GREEN}[C]${NC} 高亮显示变化的部分"
    echo -e "  ${GREEN}[D]${NC} 显示详细信息"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   -d (differences) 会高亮显示输出中变化的部分"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "如何退出 watch 命令？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} Ctrl+C"
    echo -e "  ${GREEN}[B]${NC} 按 q 键"
    echo -e "  ${GREEN}[C]${NC} 输入 exit"
    echo -e "  ${GREEN}[D]${NC} 按 Esc 键"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "A" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 A${NC}"
        echo -e "   按 Ctrl+C 可以退出 watch"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "watch 命令中，如果命令包含管道，应该怎么办？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 直接写，不用处理"
    echo -e "  ${GREEN}[B]${NC} 用引号把命令包起来"
    echo -e "  ${GREEN}[C]${NC} 用反斜杠转义"
    echo -e "  ${GREEN}[D]${NC} 不能使用管道"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   命令包含管道时必须用引号包裹，例如：watch -n 1 \"ls | grep txt\""
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要每 5 秒监控磁盘空间，应该用什么命令？"
    echo ""
    echo -e "提示：watch -n _____ \"df -h\""
    echo ""
    echo -ne "请填写空格处的数字: "
    read -r ans
    ans_clean=$(echo "$ans" | tr -d ' ')
    if [[ "$ans_clean" == "5" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 watch -n 5 \"df -h\"${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 5${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要监控文件 app.log 的行数变化，应该用什么命令统计行数？"
    echo ""
    echo -e "提示：watch -n 1 \"_____ app.log\""
    echo ""
    echo -ne "请填写空格处的命令: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]' | tr -d ' ')
    if [[ "$ans_lower" == "wc-l" || "$ans_lower" == "wcl" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 watch -n 1 \"wc -l app.log\"${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 wc -l${NC}"
        echo -e "   wc -l 用于统计文件行数"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出完整命令：每 1 秒监控 ESTABLISHED 状态的网络连接数量"
    echo ""
    echo -e "提示：使用 netstat、grep、wc 配合 watch"
    echo ""
    echo -ne "请输入完整命令: "
    read -r ans

    clean_ans=$(echo "$ans" | tr -d '"' | tr -d "'" | tr -s ' ')

    if [[ "$clean_ans" == *"watch"* ]] && [[ "$clean_ans" == *"-n"* ]] && [[ "$clean_ans" == *"1"* ]] && [[ "$clean_ans" == *"netstat"* ]] && [[ "$clean_ans" == *"ESTABLISHED"* ]] && [[ "$clean_ans" == *"wc -l"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：watch -n 1 \"netstat -an | grep ESTABLISHED | wc -l\""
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
        echo -e "${GREEN}║     🎉  恭喜过关！你已经掌握了 watch 实时监控技巧！      ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}不错！现在你可以去值班室喝咖啡了，让 watch 帮你盯着。"
        echo ""
        cleanup_sandbox
        echo -ne "${CYAN}按回车键返回...${NC}"
        read -r
        return 0
    else
        echo -e "${YELLOW}╔═══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${YELLOW}║                                                           ║${NC}"
        echo -e "${YELLOW}║     📖  还需要再练习一下，建议重新学习本关卡             ║${NC}"
        echo -e "${YELLOW}║                                                           ║${NC}"
        echo -e "${YELLOW}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}没关系，watch 命令需要多练习。要不要再来一遍？"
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
