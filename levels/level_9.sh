#!/bin/bash

#====================================================
# 第9关：资源监控员 - 学习 ulimit 和文件描述符
# 情景：师傅老王带小白学徒
# 重点：循序渐进，从生活例子讲起，兼容 macOS
#====================================================

source "$GAME_DIR/lib/common.sh"

# 检测操作系统
IS_MACOS=false
if [[ "$(uname)" == "Darwin" ]]; then
    IS_MACOS=true
fi

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level9_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX"
    cd "$SANDBOX"

    # 创建一些测试文件
    echo "这是测试文件1" > file1.txt
    echo "这是测试文件2" > file2.txt
    echo "这是测试文件3" > file3.txt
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
    show_level_header 9 "资源监控员"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 线上事故 】                             ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 凌晨3点，服务器告警响起。"
    echo -e "       资深运维工程师${GREEN}老王${NC}紧急叫醒了你..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}快起来！线上服务挂了，用户反馈无法访问！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}什么情况？！我马上看日志！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}日志里全是这个错误："
    echo ""
    echo -e "        ${RED}┌─────────────────────────────────────────┐${NC}"
    echo -e "        ${RED}│  java.io.IOException:                   │${NC}"
    echo -e "        ${RED}│  Too many open files                    │${NC}"
    echo -e "        ${RED}└─────────────────────────────────────────┘${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}Too many open files？文件太多了吗？"
    echo -e "        要不要删掉一些文件腾出空间？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}哈哈，不是磁盘空间的问题！"
    echo -e "        这是${YELLOW}文件描述符${NC}用完了！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}文件描述符？那是什么东西？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}别急，我从头给你讲。"
    echo -e "        这个知识点很重要，排查生产问题经常要用到！"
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

    setup_sandbox

    echo -e "${GREEN}【老王】${NC}我用一个生活中的例子来解释文件描述符。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：用生活例子解释 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：什么是文件描述符？（生活例子）${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}想象你去图书馆借书："
    echo ""
    echo -e "        ${WHITE}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "        ${WHITE}│  📚 图书馆规则：                                    │${NC}"
    echo -e "        ${WHITE}│                                                     │${NC}"
    echo -e "        ${WHITE}│  • 每个人最多只能同时借 ${YELLOW}10 本书${NC}                  ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  • 借书时，图书馆给你一个${CYAN}借书编号${NC}（1、2、3...）  ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  • 还书后，这个编号可以给下一本书用                 ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  • 如果你已经借了 10 本，就不能再借了！             ${WHITE}│${NC}"
    echo -e "        ${WHITE}└─────────────────────────────────────────────────────┘${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}在 Linux 系统中也是一样的道理："
    echo ""
    echo -e "        ${WHITE}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "        ${WHITE}│  🖥️  Linux 系统规则：                               │${NC}"
    echo -e "        ${WHITE}│                                                     │${NC}"
    echo -e "        ${WHITE}│  • 每个程序最多只能同时打开${YELLOW}一定数量${NC}的文件        ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  • 打开文件时，系统分配一个${CYAN}文件描述符${NC}（0、1、2...）${WHITE}│${NC}"
    echo -e "        ${WHITE}│  • 关闭文件后，这个编号可以给下一个文件用           ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  • 如果编号用完了，就报 \"Too many open files\"！    ${WHITE}│${NC}"
    echo -e "        ${WHITE}└─────────────────────────────────────────────────────┘${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}哦！所以${YELLOW}文件描述符${NC}就像是图书馆的${CYAN}借书编号${NC}！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}没错！而且不只是文件，${YELLOW}网络连接${NC}也要占用文件描述符！"
    echo ""
    echo -e "        这就是为什么高并发的服务器容易出问题："
    echo -e "        • 每个用户连接 = 1 个文件描述符"
    echo -e "        • 1000 个用户 = 1000 个文件描述符"
    echo -e "        • 再加上日志文件、配置文件..."
    echo -e "        • 很快就用完了！"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：查看当前限制 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：查看系统允许打开多少文件${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在来看看你的电脑允许同时打开多少文件。"
    echo ""
    echo -e "        使用命令：${CYAN}ulimit -n${NC}"
    echo ""
    echo -e "        ${WHITE}命令解释：${NC}"
    echo -e "        • ${CYAN}ulimit${NC} = user limit（用户限制）"
    echo -e "        • ${CYAN}-n${NC}     = number of open files（打开文件数）"
    echo ""
    echo -e "        来，输入试试：${CYAN}ulimit -n${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[终端]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：直接输入 ulimit -n${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == "ulimit -n" ]]; then
            current_limit=$(ulimit -n)
            echo -e "${GREEN}【老王】${NC}看到了！你的系统限制是 ${YELLOW}$current_limit${NC}。"
            echo ""
            echo -e "        这个数字的意思是："
            echo -e "        ${WHITE}你的程序最多只能同时打开 $current_limit 个文件/连接${NC}"
            echo ""
            if [[ $current_limit -lt 10000 ]]; then
                echo -e "        ${YELLOW}提示：${NC}对于高并发服务器，这个值通常不够用。"
                echo -e "        生产环境一般会调到 ${CYAN}65535${NC} 或更高。"
            fi
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：查看所有限制 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：查看所有系统限制${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}系统不只有文件数限制，还有其他很多限制。"
    echo ""
    echo -e "        用 ${CYAN}ulimit -a${NC} 可以一次看所有限制。"
    echo ""
    echo -e "        ${WHITE}命令解释：${NC}"
    echo -e "        • ${CYAN}-a${NC} = all（全部）"
    echo ""
    echo -e "        试试：${CYAN}ulimit -a${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[终端]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ulimit -a${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == "ulimit -a" ]]; then
            echo -e "${GREEN}【老王】${NC}输出很多对吧？我帮你挑几个重要的解释一下："
            echo ""
            echo -e "        ${WHITE}┌─────────────────────────────────────────────────────┐${NC}"
            echo -e "        ${WHITE}│  ${CYAN}open files${NC}        - 最大打开文件数（最常用！）     ${WHITE}│${NC}"
            echo -e "        ${WHITE}│  ${CYAN}max user processes${NC} - 最大进程数                   ${WHITE}│${NC}"
            echo -e "        ${WHITE}│  ${CYAN}stack size${NC}        - 栈大小                        ${WHITE}│${NC}"
            echo -e "        ${WHITE}│  ${CYAN}core file size${NC}    - 核心转储文件大小              ${WHITE}│${NC}"
            echo -e "        ${WHITE}└─────────────────────────────────────────────────────┘${NC}"
            echo ""
            echo -e "        其中 ${YELLOW}open files${NC} 就是我们刚才用 ${CYAN}ulimit -n${NC} 看到的那个！"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：软限制和硬限制 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：软限制 vs 硬限制${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}系统有两种限制：${YELLOW}软限制${NC}和${YELLOW}硬限制${NC}。"
    echo ""
    echo -e "        用图书馆来解释："
    echo ""
    echo -e "        ${WHITE}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "        ${WHITE}│  ${YELLOW}软限制（Soft Limit）${NC}                                ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  就像图书馆说：\"建议每人借 5 本\"                    ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  → 你可以临时申请多借一点（但不能超过硬限制）       ${WHITE}│${NC}"
    echo -e "        ${WHITE}│                                                     ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  ${YELLOW}硬限制（Hard Limit）${NC}                                ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  就像图书馆规定：\"每人最多借 10 本，不能再多了！\"  ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  → 这是死规定，普通用户不能突破                     ${WHITE}│${NC}"
    echo -e "        ${WHITE}└─────────────────────────────────────────────────────┘${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}查看软限制和硬限制的命令："
    echo ""
    echo -e "        ${CYAN}ulimit -Sn${NC}  查看${YELLOW}软${NC}限制（S = Soft）"
    echo -e "        ${CYAN}ulimit -Hn${NC}  查看${YELLOW}硬${NC}限制（H = Hard）"
    echo ""
    echo -e "        先试试 ${CYAN}ulimit -Sn${NC} 看软限制："
    echo ""

    while true; do
        echo -ne "${BLUE}[终端]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ulimit -Sn（注意 S 是大写）${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == "ulimit -Sn" ]]; then
            soft_limit=$(ulimit -Sn)
            echo -e "${GREEN}【老王】${NC}软限制是 ${YELLOW}$soft_limit${NC}。"
            echo ""
            echo -e "        再试试 ${CYAN}ulimit -Hn${NC} 看硬限制："
            echo ""
            break
        fi
    done

    while true; do
        echo -ne "${BLUE}[终端]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ulimit -Hn（注意 H 是大写）${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == "ulimit -Hn" ]]; then
            hard_limit=$(ulimit -Hn)
            echo -e "${GREEN}【老王】${NC}硬限制是 ${YELLOW}$hard_limit${NC}。"
            echo ""
            if [[ "$hard_limit" == "unlimited" ]]; then
                echo -e "        ${WHITE}unlimited${NC} 表示没有限制（在某些系统上会这样显示）"
            fi
            echo ""
            echo -e "        ${WHITE}记住：${NC}"
            echo -e "        • 软限制可以临时调高，但不能超过硬限制"
            echo -e "        • 硬限制需要 root 权限才能修改"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：临时调整限制 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：临时调整限制${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}如果发现限制太低，可以临时调高。"
    echo ""
    echo -e "        命令格式：${CYAN}ulimit -n <数字>${NC}"
    echo ""
    echo -e "        比如：${CYAN}ulimit -n 10000${NC}"
    echo -e "        这会把当前终端的限制提高到 10000。"
    echo ""
    echo -e "        ${RED}注意：${NC}这只对${YELLOW}当前终端${NC}有效！"
    echo -e "        关掉终端或重启后就恢复原样了。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}那如果要永久修改怎么办？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}永久修改需要编辑配置文件。在 Linux 上是："
    echo ""
    echo -e "        ${CYAN}/etc/security/limits.conf${NC}"
    echo ""
    echo -e "        添加这样的配置："
    echo ""
    echo -e "        ${WHITE}*    soft    nofile    65535${NC}"
    echo -e "        ${WHITE}*    hard    nofile    65535${NC}"
    echo ""
    echo -e "        ${WHITE}解释：${NC}"
    echo -e "        • ${CYAN}*${NC}       = 所有用户"
    echo -e "        • ${CYAN}soft${NC}    = 软限制"
    echo -e "        • ${CYAN}hard${NC}    = 硬限制"
    echo -e "        • ${CYAN}nofile${NC}  = number of files（文件数）"
    echo -e "        • ${CYAN}65535${NC}   = 具体的限制值"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第六步：查看进程打开了多少文件 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第六步：查看进程打开了多少文件${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}知道限制还不够，还要能查看进程${YELLOW}实际${NC}打开了多少文件。"
    echo ""
    echo -e "        这样才能判断是不是快超限了！"
    echo ""
    echo -e "        使用 ${CYAN}lsof${NC} 命令（list open files）"
    echo ""
    echo -e "        ${WHITE}命令解释：${NC}"
    echo -e "        • ${CYAN}lsof${NC}           = list open files（列出打开的文件）"
    echo -e "        • ${CYAN}lsof -p <PID>${NC}  = 只看指定进程（-p = process ID）"
    echo -e "        • ${CYAN}| wc -l${NC}        = 统计行数（就是文件数）"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    current_pid=$$
    echo -e "${GREEN}【老王】${NC}当前终端的进程ID是 ${YELLOW}$$${NC}"
    echo ""
    echo -e "        试试查看当前终端打开了多少文件："
    echo -e "        ${CYAN}lsof -p $$ 2>/dev/null | wc -l${NC}"
    echo ""
    echo -e "        ${WHITE}小提示：${NC}${CYAN}2>/dev/null${NC} 是把错误信息隐藏掉，让输出更干净。"
    echo ""

    while true; do
        echo -ne "${BLUE}[终端]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 lsof -p $$ 2>/dev/null | wc -l${NC}"
            continue
        fi

        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"lsof"* ]] && [[ "$user_cmd" == *"wc"* ]]; then
            echo -e "${GREEN}【老王】${NC}这就是当前终端打开的文件数量！"
            echo ""
            echo -e "        如果这个数字接近 ${CYAN}ulimit -n${NC} 的限制，"
            echo -e "        就说明快要出 \"Too many open files\" 错误了！"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第七步：实战排查流程 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第七步：实战排查流程${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}最后教你完整的排查流程。"
    echo ""
    echo -e "        当服务器报 ${RED}\"Too many open files\"${NC} 时："
    echo ""
    echo -e "        ${WHITE}┌─────────────────────────────────────────────────────┐${NC}"
    echo -e "        ${WHITE}│  ${YELLOW}Step 1:${NC} 查看系统限制                                ${WHITE}│${NC}"
    echo -e "        ${WHITE}│          ${CYAN}ulimit -n${NC}                                    ${WHITE}│${NC}"
    echo -e "        ${WHITE}│                                                     ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  ${YELLOW}Step 2:${NC} 找到出问题的进程ID                         ${WHITE}│${NC}"
    echo -e "        ${WHITE}│          ${CYAN}ps -ef | grep java${NC}  （假设是Java程序）       ${WHITE}│${NC}"
    echo -e "        ${WHITE}│                                                     ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  ${YELLOW}Step 3:${NC} 查看该进程打开的文件数                     ${WHITE}│${NC}"
    echo -e "        ${WHITE}│          ${CYAN}lsof -p <PID> | wc -l${NC}                        ${WHITE}│${NC}"
    echo -e "        ${WHITE}│                                                     ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  ${YELLOW}Step 4:${NC} 比较：如果打开数接近限制，就找到原因了！   ${WHITE}│${NC}"
    echo -e "        ${WHITE}│                                                     ${WHITE}│${NC}"
    echo -e "        ${WHITE}│  ${YELLOW}Step 5:${NC} 解决：调高限制 或 优化程序减少文件打开     ${WHITE}│${NC}"
    echo -e "        ${WHITE}└─────────────────────────────────────────────────────┘${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}明白了！先看限制，再看实际使用量，一比较就知道问题在哪了！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}没错！这就是运维排查问题的基本思路。"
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

    echo -e "${GREEN}【老王】${NC}来，我帮你总结一下今天学到的内容："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}核心概念：${NC}文件描述符 = 系统分配给打开文件的编号        ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【一句话理解】${NC}"
    echo ""
    echo -e "  文件描述符就像${CYAN}图书馆借书编号${NC}，每打开一个文件/连接就占用一个，"
    echo -e "  系统有上限，超过就报 \"Too many open files\" 错误。"
    echo ""

    echo -e "${YELLOW}【必会命令】${NC}"
    echo ""
    echo -e "  ${CYAN}ulimit -n${NC}           查看文件描述符限制"
    echo -e "  ${CYAN}ulimit -Sn${NC}          查看软限制"
    echo -e "  ${CYAN}ulimit -Hn${NC}          查看硬限制"
    echo -e "  ${CYAN}ulimit -a${NC}           查看所有限制"
    echo -e "  ${CYAN}ulimit -n 10000${NC}     临时调高限制"
    echo ""

    echo -e "${YELLOW}【查看进程打开的文件数】${NC}"
    echo ""
    echo -e "  ${CYAN}lsof -p <PID> | wc -l${NC}     统计指定进程打开的文件数"
    echo ""

    echo -e "${YELLOW}【排查 Too many open files 的步骤】${NC}"
    echo ""
    echo -e "  ${WHITE}1.${NC} ${CYAN}ulimit -n${NC}              → 看系统限制是多少"
    echo -e "  ${WHITE}2.${NC} ${CYAN}ps -ef | grep xxx${NC}      → 找到问题进程的 PID"
    echo -e "  ${WHITE}3.${NC} ${CYAN}lsof -p <PID> | wc -l${NC}  → 看该进程打开了多少文件"
    echo -e "  ${WHITE}4.${NC} 比较两个数字，找出问题所在"
    echo ""

    echo -e "${YELLOW}【永久修改限制（Linux）】${NC}"
    echo ""
    echo -e "  编辑 ${CYAN}/etc/security/limits.conf${NC}："
    echo -e "  ${WHITE}*    soft    nofile    65535${NC}"
    echo -e "  ${WHITE}*    hard    nofile    65535${NC}"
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
    echo -e "文件描述符最像下面哪个东西？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 文件的名字"
    echo -e "  ${GREEN}[B]${NC} 图书馆的借书编号"
    echo -e "  ${GREEN}[C]${NC} 文件的大小"
    echo -e "  ${GREEN}[D]${NC} 磁盘的容量"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！文件描述符就像借书编号，每打开一个文件分配一个${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   文件描述符是系统分配的编号，就像图书馆给每本借出的书分配编号"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "\"Too many open files\" 错误是什么原因？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 磁盘空间满了"
    echo -e "  ${GREEN}[B]${NC} 内存不够用了"
    echo -e "  ${GREEN}[C]${NC} 文件描述符用完了"
    echo -e "  ${GREEN}[D]${NC} CPU 过载了"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   这个错误表示进程打开的文件/连接数超过了系统限制"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "ulimit 命令中的 ${CYAN}-n${NC} 参数是什么意思？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} number - 显示数字"
    echo -e "  ${GREEN}[B]${NC} nofile - 文件描述符数量"
    echo -e "  ${GREEN}[C]${NC} network - 网络连接数"
    echo -e "  ${GREEN}[D]${NC} name - 名称"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！-n 表示 number of open files${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -n 是 number of open files 的缩写，表示文件描述符数量"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "软限制和硬限制的关系是？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 软限制是当前生效的，可以调整但不能超过硬限制"
    echo -e "  ${GREEN}[B]${NC} 硬限制是当前生效的，软限制是备用的"
    echo -e "  ${GREEN}[C]${NC} 两个是一样的，只是叫法不同"
    echo -e "  ${GREEN}[D]${NC} 软限制用于软件，硬限制用于硬件"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "A" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 A${NC}"
        echo -e "   软限制可以临时调整，但不能超过硬限制这个上限"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "查看软限制用什么命令？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} ulimit -n"
    echo -e "  ${GREEN}[B]${NC} ulimit -Sn"
    echo -e "  ${GREEN}[C]${NC} ulimit -Hn"
    echo -e "  ${GREEN}[D]${NC} ulimit -an"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！-S 表示 Soft（软限制）${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -S 表示 Soft（软），-H 表示 Hard（硬）"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "lsof 命令是什么的缩写？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} list socket files"
    echo -e "  ${GREEN}[B]${NC} list open files"
    echo -e "  ${GREEN}[C]${NC} load system files"
    echo -e "  ${GREEN}[D]${NC} linux system overview"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！lsof = list open files${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   lsof = list open files，列出打开的文件"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要查看文件描述符限制，应该输入什么命令？"
    echo ""
    echo -e "ulimit ____"
    echo ""
    echo -ne "请填写参数: "
    read -r ans
    ans_clean=$(echo "$ans" | tr -d ' ')
    if [[ "$ans_clean" == "-n" ]]; then
        echo -e "${GREEN}✅ 正确！ulimit -n 查看文件描述符限制${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 -n${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出查看进程 ${YELLOW}8888${NC} 打开了多少文件的完整命令"
    echo ""
    echo -e "提示：用 lsof 命令，配合 wc -l 统计"
    echo ""
    echo -ne "请输入命令: "
    read -r ans

    clean_ans=$(echo "$ans" | tr -d '"' | tr -d "'" | tr -s ' ')

    if [[ "$clean_ans" == *"lsof"* ]] && [[ "$clean_ans" == *"-p"* ]] && [[ "$clean_ans" == *"8888"* ]] && [[ "$clean_ans" == *"wc"* ]] && [[ "$clean_ans" == *"-l"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：lsof -p 8888 | wc -l"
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
        echo -e "${GREEN}║     恭喜过关！你已经掌握了文件描述符监控技巧！           ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}很好！现在你能独立排查 \"Too many open files\" 错误了。"
        echo -e "        这对高并发系统的运维非常重要！"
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
        echo -e "${GREEN}【老王】${NC}没关系，文件描述符的概念确实需要多消化一下。"
        echo -e "        记住图书馆借书的例子，会更容易理解！"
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
