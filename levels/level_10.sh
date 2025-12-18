#!/bin/bash

#====================================================
# 第10关：进程侦探 - 学习 lsof 统计进程文件
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level10_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX"
    cd "$SANDBOX"

    # 创建一些测试文件用于演示
    touch test1.txt test2.txt test3.conf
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
    show_level_header 10 "进程侦探"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 服务器告警 】                           ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 你已经跟着${GREEN}老王${NC}学习了一段时间，今天凌晨服务器突然告警..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}小伙子，快起来！服务器资源占用异常，文件描述符快用完了！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}什么是文件描述符？严重吗？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}在 Linux 里，${YELLOW}一切皆文件${NC}！"
    echo -e "        普通文件、网络连接、管道、设备...都是文件。"
    echo -e "        每个进程打开的文件都有一个编号，叫文件描述符。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}系统文件描述符是有上限的，如果某个进程打开了太多文件不释放，"
    echo -e "        其他进程就无法打开新文件了，服务就会崩溃！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}那怎么找出是哪个进程搞的鬼？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}这就要用到 ${YELLOW}lsof${NC} 这个神器了！"
    echo -e "        lsof 是 ${CYAN}List Open Files${NC} 的缩写，是进程侦探的超级工具。"
    echo -e "        它能列出系统中所有进程打开的文件！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}听起来很强大！怎么用？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}来，我手把手教你。这个技能在排查线上问题时非常关键！"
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

    #----- 第一步：认识 lsof 输出 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：认识 lsof 的输出格式${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}lsof 直接运行会列出所有打开的文件，输出内容非常多。"
    echo -e "        让我先给你看看它的输出格式："
    echo ""
    echo -e "${CYAN}        COMMAND  PID  USER   FD   TYPE DEVICE SIZE/OFF NODE NAME${NC}"
    echo -e "${WHITE}        bash     123  user   0u   CHR  136,0      0t0    3 /dev/pts/0${NC}"
    echo -e "${WHITE}        vim      456  user   3r   REG  253,0     1024   89 /tmp/file.txt${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}每一列的含义："
    echo -e "        ${YELLOW}COMMAND${NC}  - 进程名（如 bash、vim、java）"
    echo -e "        ${YELLOW}PID${NC}      - 进程 ID"
    echo -e "        ${YELLOW}USER${NC}     - 运行用户"
    echo -e "        ${YELLOW}FD${NC}       - 文件描述符（0=输入, 1=输出, 2=错误, 数字=打开的文件）"
    echo -e "        ${YELLOW}TYPE${NC}     - 文件类型（REG=普通文件, CHR=字符设备, DIR=目录）"
    echo -e "        ${YELLOW}NAME${NC}     - 文件名或路径"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：提取进程名 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：提取第一列（进程名）${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}我们要统计各进程打开的文件数，首先要提取进程名。"
    echo -e "        这就要用到 ${CYAN}awk${NC} 命令。"
    echo ""
    echo -e "        ${WHITE}awk${NC} 是文本处理三剑客之一，擅长处理列数据。"
    echo -e "        ${CYAN}awk '{print \$1}'${NC} 表示打印每行的第一列（\$1 代表第一列）"
    echo ""
    echo -e "        试试这个命令："
    echo -e "        ${CYAN}echo \"bash 123 user\" | awk '{print \$1}'${NC}"
    echo ""
    echo -e "        会输出：${WHITE}bash${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        # 空命令跳过
        [[ -z "$user_cmd" ]] && continue

        # 提示命令
        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 echo \"bash 123 user\" | awk '{print \$1}'${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        # 检查是否包含关键命令
        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")
        if [[ "$clean_cmd" == *"awk"* ]] && [[ "$clean_cmd" == *"print"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}对！${NC}awk 成功提取出了第一列。"
            echo -e "        这样我们就能从 lsof 的输出中提取出进程名了。"
            echo ""
            break
        fi
    done

    echo -e "${WHITE}(输入 hint 可获取提示，可自由尝试其他命令)${NC}"
    echo ""
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：排序和去重计数 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：排序 + 去重计数${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在我们有了一堆进程名，比如："
    echo -e "        ${WHITE}bash${NC}"
    echo -e "        ${WHITE}bash${NC}"
    echo -e "        ${WHITE}vim${NC}"
    echo -e "        ${WHITE}bash${NC}"
    echo -e "        ${WHITE}vim${NC}"
    echo ""
    echo -e "        怎么统计每个进程出现了多少次呢？"
    echo ""

    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}需要三个步骤："
    echo ""
    echo -e "        ${YELLOW}1. sort${NC} - 先排序，把相同的放在一起"
    echo -e "        ${YELLOW}2. uniq -c${NC} - 统计每个重复项的数量"
    echo -e "        ${YELLOW}3. sort -nr${NC} - 按数量倒序排列"
    echo ""

    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}${CYAN}uniq -c${NC} 命令很重要："
    echo -e "        ${WHITE}uniq${NC} 是去重命令"
    echo -e "        ${WHITE}-c${NC} 参数表示统计每行出现的次数"
    echo -e "        ${RED}注意：${NC}uniq 只能识别相邻的重复行，所以必须先 sort！"
    echo ""
    echo -e "        ${CYAN}sort -nr${NC} 的参数："
    echo -e "        ${WHITE}-n${NC}  按数字大小排序（不是字符）"
    echo -e "        ${WHITE}-r${NC}  倒序（从大到小）"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：完整命令组合 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：组合成完整命令${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}好，现在把所有部分串起来："
    echo ""
    echo -e "        ${CYAN}lsof -n | awk '{print \$1}' | sort | uniq -c | sort -nr${NC}"
    echo ""
    echo -e "        我来分解一下这个长命令："
    echo ""
    echo -e "        ${WHITE}lsof -n${NC}              列出所有打开的文件（-n 不解析主机名，更快）"
    echo -e "          ${WHITE}↓${NC}"
    echo -e "        ${WHITE}| awk '{print \$1}'${NC}   提取第一列（进程名）"
    echo -e "          ${WHITE}↓${NC}"
    echo -e "        ${WHITE}| sort${NC}               排序（把相同进程名放一起）"
    echo -e "          ${WHITE}↓${NC}"
    echo -e "        ${WHITE}| uniq -c${NC}            统计每个进程名出现的次数"
    echo -e "          ${WHITE}↓${NC}"
    echo -e "        ${WHITE}| sort -nr${NC}           按数量倒序排列（最多的在前面）"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：实际演示 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：看看实际效果${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}lsof 完整运行需要 root 权限，我们先看看部分结果："
    echo ""
    echo -e "${CYAN}执行：lsof -n | awk '{print \$1}' | sort | uniq -c | sort -nr | head${NC}"
    echo ""
    echo -e "${WHITE}执行结果：${NC}"
    echo -e "${CYAN}────────────────────────────────────────${NC}"
    lsof -n 2>/dev/null | awk '{print $1}' | sort | uniq -c | sort -nr | head -10 || echo "(需要更高权限查看完整结果)"
    echo -e "${CYAN}────────────────────────────────────────${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}看到了吧？每一行显示："
    echo -e "        ${YELLOW}数字${NC} = 该进程打开的文件数量"
    echo -e "        ${YELLOW}进程名${NC} = 进程的命令名"
    echo ""
    echo -e "        数字越大，说明这个进程打开的文件越多！"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第六步：其他实用用法 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第六步：lsof 的其他实用技巧${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}lsof 还有很多实用的场景，我给你列几个常用的："
    echo ""
    echo -e "${YELLOW}【1】查看端口占用${NC}"
    echo -e "     ${CYAN}lsof -i :8080${NC}"
    echo -e "     快速找出是哪个进程占用了 8080 端口"
    echo ""

    echo -e "${YELLOW}【2】查看某进程打开的文件${NC}"
    echo -e "     ${CYAN}lsof -p 进程ID${NC}"
    echo -e "     查看指定进程打开了哪些文件"
    echo ""

    echo -e "${YELLOW}【3】查看某用户打开的文件${NC}"
    echo -e "     ${CYAN}lsof -u username${NC}"
    echo -e "     查看某个用户的所有进程打开的文件"
    echo ""

    echo -e "${YELLOW}【4】查看被删除但仍占用空间的文件${NC}"
    echo -e "     ${CYAN}lsof | grep deleted${NC}"
    echo -e "     找出已删除但进程还在使用的文件（这些文件会占用磁盘空间！）"
    echo ""

    echo -e "${GREEN}【老王】${NC}这些技巧在排查线上问题时非常有用，建议你记下来。"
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
    echo -e "${WHITE}│  ${YELLOW}核心命令：${NC}lsof -n | awk '{print \$1}' | sort | uniq -c | sort -nr  ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【命令分解】${NC}"
    echo ""
    echo -e "  ${CYAN}lsof -n${NC}         列出所有打开的文件（-n 不解析主机名）"
    echo -e "  ${CYAN}awk '{print \$1}'${NC}  提取第一列（进程名）"
    echo -e "  ${CYAN}sort${NC}            排序（相同的放一起）"
    echo -e "  ${CYAN}uniq -c${NC}         统计重复行的数量"
    echo -e "  ${CYAN}sort -nr${NC}        按数字倒序排列（-n数字 -r倒序）"
    echo ""

    echo -e "${YELLOW}【文本处理三剑客】${NC}"
    echo ""
    echo -e "  ${CYAN}awk${NC}      列处理专家，提取字段"
    echo -e "  ${CYAN}sort${NC}     排序工具"
    echo -e "  ${CYAN}uniq${NC}     去重和计数"
    echo ""

    echo -e "${YELLOW}【lsof 输出格式】${NC}"
    echo ""
    echo -e "  ${WHITE}COMMAND${NC}  - 进程名"
    echo -e "  ${WHITE}PID${NC}      - 进程ID"
    echo -e "  ${WHITE}USER${NC}     - 用户"
    echo -e "  ${WHITE}FD${NC}       - 文件描述符（0/1/2 或数字）"
    echo -e "  ${WHITE}TYPE${NC}     - 文件类型（REG/DIR/CHR）"
    echo -e "  ${WHITE}NAME${NC}     - 文件路径"
    echo ""

    echo -e "${YELLOW}【常用场景】${NC}"
    echo ""
    echo -e "  • ${CYAN}lsof -i :端口${NC}        查看端口占用"
    echo -e "  • ${CYAN}lsof -p PID${NC}          查看进程打开的文件"
    echo -e "  • ${CYAN}lsof -u user${NC}         查看用户打开的文件"
    echo -e "  • ${CYAN}lsof | grep deleted${NC}  找出被删除但仍占用空间的文件"
    echo ""

    echo -e "${YELLOW}【重要概念】${NC}"
    echo ""
    echo -e "  ${RED}⚠️  Linux 中"一切皆文件"${NC}"
    echo -e "  ${RED}⚠️  文件描述符是有上限的，用完会导致服务崩溃${NC}"
    echo -e "  ${RED}⚠️  完整的 lsof 通常需要 root 权限${NC}"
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
    echo -e "lsof 命令的全称是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} List System Open Files"
    echo -e "  ${GREEN}[B]${NC} Linux System Of Files"
    echo -e "  ${GREEN}[C]${NC} List Open Files"
    echo -e "  ${GREEN}[D]${NC} List Of System Files"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   lsof = List Open Files（列出打开的文件）"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "命令 ${CYAN}awk '{print \$1}'${NC} 的作用是？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 打印所有列"
    echo -e "  ${GREEN}[B]${NC} 打印第一列"
    echo -e "  ${GREEN}[C]${NC} 打印第一行"
    echo -e "  ${GREEN}[D]${NC} 打印一个空格"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   awk 中 \$1 代表第一列，\$2 代表第二列，以此类推"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}uniq -c${NC} 的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 删除重复行"
    echo -e "  ${GREEN}[B]${NC} 只显示唯一行"
    echo -e "  ${GREEN}[C]${NC} 统计每行出现的次数"
    echo -e "  ${GREEN}[D]${NC} 删除空行"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   uniq -c 会在每行前面显示该行重复的次数"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}sort -nr${NC} 中的 -n 和 -r 分别表示什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} -n 数字排序, -r 倒序"
    echo -e "  ${GREEN}[B]${NC} -n 不排序, -r 随机"
    echo -e "  ${GREEN}[C]${NC} -n 名称排序, -r 递归"
    echo -e "  ${GREEN}[D]${NC} -n 正序, -r 删除"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "A" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 A${NC}"
        echo -e "   -n 按数字大小排序（不是字符），-r 倒序（从大到小）"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "为什么 ${CYAN}uniq -c${NC} 前面要先用 ${CYAN}sort${NC}？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 提高速度"
    echo -e "  ${GREEN}[B]${NC} uniq 只能识别相邻的重复行"
    echo -e "  ${GREEN}[C]${NC} 减少内存占用"
    echo -e "  ${GREEN}[D]${NC} 没有原因，可以不用"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   uniq 只能去除相邻的重复行，所以必须先 sort 把相同内容放一起"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要查看 8080 端口被哪个进程占用，应该用什么命令？"
    echo ""
    echo -e "提示：lsof _____ :8080"
    echo ""
    echo -ne "请填写空格处的参数: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "-i" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 lsof -i :8080${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 -i${NC}"
        echo -e "   lsof -i 用于查看网络连接，-i :端口号 查看特定端口"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "lsof -n 中的 -n 参数有什么作用？"
    echo ""
    echo -e "提示：不解析______，加快速度"
    echo ""
    echo -ne "请填写空格处的词（主机名/用户名/端口号）: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "主机名" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是：主机名${NC}"
        echo -e "   -n 参数让 lsof 不解析主机名，可以大幅提高执行速度"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出完整命令：统计各进程打开文件数量并按数量倒序排列"
    echo ""
    echo -e "格式：lsof ... | awk ... | sort ... | uniq ... | sort ..."
    echo ""
    echo -ne "请输入完整命令: "
    read -r ans

    clean_ans=$(echo "$ans" | tr -d '"' | tr -d "'" | tr -s ' ')

    if [[ "$clean_ans" == *"lsof"* ]] && [[ "$clean_ans" == *"awk"* ]] && [[ "$clean_ans" == *"print"* ]] && [[ "$clean_ans" == *"sort"* ]] && [[ "$clean_ans" == *"uniq"* ]] && [[ "$clean_ans" == *"-c"* ]] && [[ "$clean_ans" == *"-nr"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：lsof -n | awk '{print \$1}' | sort | uniq -c | sort -nr"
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
        echo -e "${GREEN}║     恭喜过关！你已经掌握了 lsof 进程侦探技巧！           ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}很好！lsof 是排查线上问题的利器，你已经掌握了核心用法。"
        echo -e "        记住：${YELLOW}一切皆文件${NC}，lsof 能帮你看透一切！"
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
        echo -e "${GREEN}【老王】${NC}lsof 的管道组合确实有点复杂，多练几遍就熟了。要不要再来一遍？"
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
