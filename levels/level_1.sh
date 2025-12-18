#!/bin/bash

#====================================================
# 第1关：文件清理大师 - 学习 xargs 批量删除文件
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level1_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX"
    cd "$SANDBOX"

    # 创建测试文件
    for i in {1..15}; do
        touch "log_0200049119027310889_001_$i.txt"
    done
    for i in {1..10}; do
        touch "log_normal_$i.txt"
    done
    for i in {1..5}; do
        touch "config_$i.conf"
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
    show_level_header 1 "文件清理大师"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 实习第一天 】                           ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 你是刚入职的运维实习生，今天是第一天上班。"
    echo -e "       资深运维工程师${GREEN}老王${NC}是你的师傅，他正在处理一个紧急问题..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}小伙子，来得正好！服务器磁盘快满了，要赶紧清理。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}好的师傅！需要我做什么？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}这个目录下有几万个临时文件，都是之前跑批任务生成的。"
    echo -e "        其中有一批编号是 ${YELLOW}0200049119027310889_001${NC} 的文件已经没用了，"
    echo -e "        需要删掉。你知道怎么删吗？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}用 rm 命令？直接 rm *.txt？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}${RED}千万别！${NC}那样会把所有 txt 文件都删了！"
    echo -e "        而且文件太多，直接用 rm 会报错："
    echo ""
    echo -e "        ${RED}bash: /bin/rm: Argument list too long${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}来，我教你一个实用的技巧 - ${YELLOW}xargs 批量处理${NC}。"
    echo -e "        这是运维必备技能，学会了受用终身！"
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

    echo -e "${GREEN}【老王】${NC}我先给你创建一个练习环境，免得搞坏生产服务器，哈哈。"
    echo ""

    setup_sandbox

    echo -e "        练习目录：${CYAN}$SANDBOX${NC}"
    echo -e "        我在里面放了一些测试文件。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：ls 查看文件 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：先看看目录里有什么文件${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}做任何操作之前，先看清楚情况。输入 ${CYAN}ls${NC} 看看有什么文件。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        # 空命令跳过
        [[ -z "$user_cmd" ]] && continue

        # 提示命令
        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ls 查看当前目录的文件${NC}"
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
            echo -e "${GREEN}【老王】${NC}看到了吧？有 30 个文件。其中：${NC}"
            echo -e "        • ${YELLOW}log_0200049119027310889_001_xxx.txt${NC} - 要删除的（15个）"
            echo -e "        • log_normal_xxx.txt - 正常日志（10个）"
            echo -e "        • config_xxx.conf - 配置文件（5个）"
            echo ""
            break
        fi
    done

    echo -e "${WHITE}(输入 hint 可获取提示，可自由尝试其他命令)${NC}"
    echo ""
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：grep 过滤 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：用 grep 筛选出要删除的文件${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在我们要找出包含 ${YELLOW}0200049119027310889_001${NC} 的文件。"
    echo -e "        这就要用到 ${CYAN}grep${NC} 命令了。"
    echo ""
    echo -e "        ${WHITE}grep${NC} 是一个文本搜索工具，可以从输入中筛选出匹配的行。"
    echo ""
    echo -e "        用法：${CYAN}grep \"要搜索的内容\"${NC}"
    echo ""
    echo -e "        我们把 ls 的结果通过 ${CYAN}管道 |${NC} 传给 grep："
    echo ""
    echo -e "        ${CYAN}ls | grep \"0200049119027310889_001\"${NC}"
    echo ""
    echo -e "        ${WHITE}|${NC} 管道符的作用：把前面命令的输出，作为后面命令的输入"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ls | grep \"0200049119027310889_001\"${NC}"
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

        if [[ "$clean_cmd" == *"ls"* ]] && [[ "$clean_cmd" == *"grep"* ]] && [[ "$clean_cmd" == *"0200049119027310889_001"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}很好！${NC}现在只显示了我们要删除的 15 个文件。"
            echo -e "        其他文件被过滤掉了，这样就不会误删了。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：理解 xargs -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：认识 xargs - 参数转换神器${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在问题来了：我们筛选出了文件名，但怎么传给 rm 命令呢？"
    echo ""

    echo -e "${BLUE}【 你 】${NC}直接 ls | grep xxx | rm 不行吗？"
    echo ""

    echo -e "${GREEN}【老王】${NC}不行。rm 命令需要文件名作为${YELLOW}参数${NC}，不是从管道读取。"
    echo ""
    echo -e "        这就是 ${CYAN}xargs${NC} 的用武之地！"
    echo ""
    echo -e "        ${WHITE}xargs 的作用：${NC}"
    echo -e "        把管道传来的内容，转换成后面命令的参数"
    echo ""
    echo -e "        举个例子："
    echo -e "        ${CYAN}echo \"file1 file2 file3\" | xargs rm${NC}"
    echo ""
    echo -e "        相当于执行："
    echo -e "        ${CYAN}rm file1 file2 file3${NC}"
    echo ""
    echo -e "        ${WHITE}为什么要用 -n 参数？${NC}"
    echo -e "        当文件特别多时，一次性传太多参数会报错。"
    echo -e "        ${CYAN}-n 10${NC} 表示每次只传 10 个参数，分批执行。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：完整命令 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：组合完整命令${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}好，现在把所有部分组合起来："
    echo ""
    echo -e "        ${CYAN}ls | grep \"0200049119027310889_001\" | xargs -n 10 rm -f${NC}"
    echo ""
    echo -e "        我来分解一下这个命令："
    echo ""
    echo -e "        ${WHITE}ls${NC}                              列出所有文件"
    echo -e "          ${WHITE}↓${NC}"
    echo -e "        ${WHITE}| grep \"0200049119027310889_001\"${NC}  筛选包含这个编号的文件"
    echo -e "          ${WHITE}↓${NC}"
    echo -e "        ${WHITE}| xargs -n 10${NC}                   每次取 10 个文件名"
    echo -e "          ${WHITE}↓${NC}"
    echo -e "        ${WHITE}rm -f${NC}                           删除（-f 表示强制，不提示）"
    echo ""
    echo ""
    echo -e "        ${YELLOW}⚠️ 安全提醒：${NC}删除前一定要先不加 rm 执行，确认文件列表！"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：实际操作 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：动手操作！${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在你来操作。先输入完整的删除命令："
    echo ""
    echo -e "        ${CYAN}ls | grep \"0200049119027310889_001\" | xargs -n 10 rm -f${NC}"
    echo ""
    echo -e "        别紧张，这是练习环境，删错了也没关系。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：ls | grep \"0200049119027310889_001\" | xargs -n 10 rm -f${NC}"
            continue
        fi

        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行中...${NC}"
        eval "$user_cmd" 2>&1
        echo ""

        if [[ "$clean_cmd" == *"ls"* ]] && [[ "$clean_cmd" == *"grep"* ]] && [[ "$clean_cmd" == *"xargs"* ]] && [[ "$clean_cmd" == *"rm"* ]]; then
            echo -e "${GREEN}执行完成！${NC}"
            echo ""
            break
        fi
    done

    echo -e "${GREEN}【老王】${NC}好，现在用 ls 看看还剩什么文件？"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ls 查看当前文件${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == "ls" ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}漂亮！${NC}那 15 个临时文件已经被删除了！"
            echo -e "        剩下的 15 个文件（10个日志 + 5个配置）完好无损。"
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

    echo -e "${GREEN}【老王】${NC}来，我帮你总结一下今天学到的内容："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}核心命令：${NC}ls | grep \"关键词\" | xargs -n 数量 rm -f        ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【命令分解】${NC}"
    echo ""
    echo -e "  ${CYAN}ls${NC}           列出目录中的文件"
    echo -e "  ${CYAN}|${NC}            管道符，连接两个命令"
    echo -e "  ${CYAN}grep${NC}         文本搜索过滤工具"
    echo -e "  ${CYAN}xargs${NC}        将输入转换为命令参数"
    echo -e "  ${CYAN}-n 10${NC}        每次处理 10 个（避免参数过长）"
    echo -e "  ${CYAN}rm -f${NC}        强制删除（不提示确认）"
    echo ""

    echo -e "${YELLOW}【使用场景】${NC}"
    echo ""
    echo -e "  • 批量删除包含特定关键词的文件"
    echo -e "  • 处理大量文件（避免 \"Argument list too long\" 错误）"
    echo -e "  • 配合其他命令进行批量操作"
    echo ""

    echo -e "${YELLOW}【安全提醒】${NC}"
    echo ""
    echo -e "  ${RED}⚠️  删除前先执行不带 rm 的命令，确认文件列表！${NC}"
    echo -e "  ${RED}⚠️  生产环境操作要格外小心！${NC}"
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
    echo -e "管道符 ${CYAN}|${NC} 的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 表示\"或者\"的意思"
    echo -e "  ${GREEN}[B]${NC} 把前面命令的输出作为后面命令的输入"
    echo -e "  ${GREEN}[C]${NC} 同时执行两个命令"
    echo -e "  ${GREEN}[D]${NC} 文件分隔符"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   管道符把前面命令的输出传递给后面的命令作为输入"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}grep${NC} 命令的主要功能是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 复制文件"
    echo -e "  ${GREEN}[B]${NC} 移动文件"
    echo -e "  ${GREEN}[C]${NC} 搜索/过滤文本"
    echo -e "  ${GREEN}[D]${NC} 压缩文件"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   grep 是文本搜索过滤工具"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}xargs${NC} 命令的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 显示文件内容"
    echo -e "  ${GREEN}[B]${NC} 将输入转换为命令的参数"
    echo -e "  ${GREEN}[C]${NC} 查找文件"
    echo -e "  ${GREEN}[D]${NC} 压缩文件"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   xargs 把管道传来的内容转换成命令参数"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}xargs -n 10${NC} 中的 -n 10 表示什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 最多执行 10 次"
    echo -e "  ${GREEN}[B]${NC} 跳过前 10 个"
    echo -e "  ${GREEN}[C]${NC} 每次传递 10 个参数给后面的命令"
    echo -e "  ${GREEN}[D]${NC} 延迟 10 秒执行"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   -n 10 表示每次取 10 个参数传给后面的命令"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}rm -f${NC} 中的 -f 参数表示什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 只删除文件夹"
    echo -e "  ${GREEN}[B]${NC} 强制删除，不提示确认"
    echo -e "  ${GREEN}[C]${NC} 快速删除"
    echo -e "  ${GREEN}[D]${NC} 删除前备份"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -f (force) 强制删除，不会询问确认"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要筛选出文件名中包含 ${YELLOW}error${NC} 的文件，应该用什么命令组合？"
    echo ""
    echo -e "提示：ls | ______ \"error\""
    echo ""
    echo -ne "请填写空格处的命令: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "grep" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 ls | grep \"error\"${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 grep${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要删除所有包含 ${YELLOW}temp_2024${NC} 的文件，完整命令是？"
    echo ""
    echo -e "ls | grep \"temp_2024\" | ______ -n 10 rm -f"
    echo ""
    echo -ne "请填写空格处的命令: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "xargs" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 xargs${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出完整命令：删除所有包含 ${YELLOW}backup_old${NC} 的文件"
    echo ""
    echo -e "格式：ls | grep \"xxx\" | xargs -n 10 rm -f"
    echo ""
    echo -ne "请输入完整命令: "
    read -r ans

    clean_ans=$(echo "$ans" | tr -d '"' | tr -d "'" | tr -s ' ')

    if [[ "$clean_ans" == *"ls"* ]] && [[ "$clean_ans" == *"grep"* ]] && [[ "$clean_ans" == *"backup_old"* ]] && [[ "$clean_ans" == *"xargs"* ]] && [[ "$clean_ans" == *"rm"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：ls | grep \"backup_old\" | xargs -n 10 rm -f"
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
        echo -e "${GREEN}║     🎉  恭喜过关！你已经掌握了 xargs 批量删除技巧！      ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}不错嘛小伙子，学得挺快！明天教你统计文件数量。"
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
        echo -e "${GREEN}【老王】${NC}没关系，这个命令确实需要多练习。要不要再来一遍？"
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
