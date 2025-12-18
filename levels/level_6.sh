#!/bin/bash

#====================================================
# 第6关：磁盘管理员 - 学习 du 查看目录大小
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level6_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX"
    cd "$SANDBOX"

    # 创建不同大小的目录和文件
    mkdir -p {logs,backup,database,config,temp,cache}

    # 创建不同大小的文件
    dd if=/dev/zero of=logs/app.log bs=1M count=10 2>/dev/null
    dd if=/dev/zero of=logs/error.log bs=1M count=5 2>/dev/null
    dd if=/dev/zero of=backup/backup_2024.tar.gz bs=1M count=50 2>/dev/null
    dd if=/dev/zero of=database/users.db bs=1M count=100 2>/dev/null
    dd if=/dev/zero of=database/orders.db bs=1M count=150 2>/dev/null
    dd if=/dev/zero of=temp/temp1.tmp bs=1K count=500 2>/dev/null
    dd if=/dev/zero of=temp/temp2.tmp bs=1K count=300 2>/dev/null
    dd if=/dev/zero of=cache/cache.dat bs=1M count=20 2>/dev/null
    echo "app_version=1.0" > config/app.conf
    echo "db_host=localhost" > config/db.conf

    # 创建额外的 project 目录用于练习
    mkdir -p project/{src,docs,tests,dist}
    dd if=/dev/zero of=project/src/main.js bs=1M count=2 2>/dev/null
    dd if=/dev/zero of=project/dist/bundle.js bs=1M count=8 2>/dev/null
    dd if=/dev/zero of=project/docs/manual.pdf bs=1M count=3 2>/dev/null
    echo "test file" > project/tests/test.js

    # 创建隐藏目录
    mkdir -p .cache
    dd if=/dev/zero of=.cache/data.tmp bs=1M count=15 2>/dev/null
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
    show_level_header 6 "磁盘管理员"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 实习第六天 】                           ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 你是运维实习生，今天正在检查系统状态时，"
    echo -e "       监控平台突然发出警报..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}小伙子，快过来！服务器磁盘使用率已经到 92% 了！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}这么严重？！师傅，我们要怎么处理？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}别慌，这种情况很常见。首先要找出哪些目录占用空间最大。"
    echo -e "        你知道怎么查看目录大小吗？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}用 ls 命令？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}ls 只能看文件名，看不到文件大小。虽然 ls -lh 可以看到，"
    echo -e "        但对于目录，它不会统计目录里所有文件的总大小。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}这种时候就要用 ${YELLOW}du${NC} 命令了！"
    echo -e "        ${YELLOW}du${NC} 是 disk usage 的缩写，专门用来查看磁盘空间占用。"
    echo -e "        这是运维日常工作必备的技能！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}好的师傅，请教我！"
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

    echo -e "${GREEN}【老王】${NC}我先给你创建一个练习环境，里面有各种大小的文件和目录。"
    echo ""

    setup_sandbox

    echo -e "        练习目录：${CYAN}$SANDBOX${NC}"
    echo -e "        我创建了一些模拟数据，方便你学习。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：du 基本用法 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：认识 du 命令 - 查看目录大小${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}du 命令用于查看文件和目录的磁盘使用量。"
    echo -e "        先试试最基本的用法，查看 logs 目录的大小："
    echo ""
    echo -e "        ${CYAN}du logs${NC}"
    echo ""
    echo -e "        你来试试。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        # 空命令跳过
        [[ -z "$user_cmd" ]] && continue

        # 提示命令
        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 du logs 查看 logs 目录大小${NC}"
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
        if [[ "$user_cmd" =~ ^du[[:space:]]+logs$ ]]; then
            echo -e "${GREEN}【老王】${NC}看到了吧？数字表示文件大小，默认以 ${YELLOW}KB${NC} 为单位。"
            echo -e "        最后一行显示整个目录的总大小。"
            echo -e "        但这个数字不太直观，对吧？"
            echo ""
            break
        fi
    done

    echo -e "${WHITE}(输入 hint 可获取提示，可自由尝试其他命令)${NC}"
    echo ""
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：du -h 人类可读格式 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：du -h - 使用人类可读的格式${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}默认的 KB 单位看着不舒服，我们加个 ${YELLOW}-h${NC} 参数。"
    echo -e "        ${YELLOW}-h${NC} 代表 human-readable，人类可读格式。"
    echo -e "        它会自动显示 K、M、G 这些单位，更直观。"
    echo ""
    echo -e "        现在试试：${CYAN}du -h database${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 du -h database${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" =~ ^du[[:space:]]+-h[[:space:]]+database$ ]] || [[ "$user_cmd" =~ ^du[[:space:]]+database[[:space:]]+-h$ ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}好！${NC}现在显示的是 M（兆字节），是不是清楚多了？"
            echo -e "        database 目录里有 250M 的数据。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：du -s 只显示总计 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：du -s - 只显示总计${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}刚才的命令会列出目录里每个文件，有时候信息太多。"
    echo -e "        如果我们只想知道目录的总大小，可以加 ${YELLOW}-s${NC} 参数。"
    echo -e "        ${YELLOW}-s${NC} 代表 summary，汇总的意思。"
    echo ""
    echo -e "        试试：${CYAN}du -sh database${NC}"
    echo ""
    echo -e "        ${WHITE}-s 和 -h 可以组合使用，这是最常用的组合！${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 du -sh database${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        clean_cmd=$(echo "$user_cmd" | tr -d ' ')

        if [[ "$clean_cmd" == "du-shdatabase" ]] || [[ "$clean_cmd" == "du-hsdatabase" ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}完美！${NC}现在只显示一行，直接告诉你目录总大小是 250M。"
            echo -e "        这就是 ${YELLOW}du -sh${NC} 的强大之处！"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：du -sh * 查看所有目录 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：du -sh * - 查看所有目录的大小${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}在实际工作中，我们经常需要快速查看当前目录下"
    echo -e "        所有子目录的大小，找出哪个占用空间最大。"
    echo ""
    echo -e "        这时候用 ${YELLOW}*${NC} 通配符就可以了！"
    echo ""
    echo -e "        输入：${CYAN}du -sh *${NC}"
    echo ""
    echo -e "        这会显示当前目录下所有文件和目录的大小。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 du -sh *${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        clean_cmd=$(echo "$user_cmd" | tr -d ' ')

        if [[ "$clean_cmd" == "du-sh*" ]] || [[ "$clean_cmd" == "du-hs*" ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}很好！${NC}一眼就能看出："
            echo -e "        • ${YELLOW}database${NC} 目录最大 (250M)"
            echo -e "        • ${YELLOW}backup${NC} 也不小 (50M)"
            echo -e "        • ${YELLOW}config${NC} 很小 (4.0K)"
            echo ""
            echo -e "        这是磁盘清理的第一步！"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：配合 sort 排序 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：排序找出最大目录${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}如果目录很多，我们可以配合 ${YELLOW}sort${NC} 命令排序。"
    echo -e "        ${YELLOW}sort -h${NC} 可以识别 K、M、G 单位，智能排序。"
    echo -e "        ${YELLOW}sort -hr${NC} 加上 ${YELLOW}-r${NC} 参数，最大的排在最前面。"
    echo ""
    echo -e "        试试：${CYAN}du -sh * | sort -hr${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 du -sh * | sort -hr${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" =~ du.*-.*sh.*\*.*sort.*-.*hr ]] || [[ "$user_cmd" =~ du.*-.*hs.*\*.*sort.*-.*hr ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}完美！${NC}现在一目了然，database 250M 排第一位！"
            echo -e "        如果要清理磁盘，就优先检查这个目录。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第六步：深入查看 database 目录 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第六步：深入分析大目录${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}找到大目录后，要深入看看里面是什么文件占用空间。"
    echo -e "        用 ${CYAN}du -h${NC} 查看目录内部详情："
    echo ""
    echo -e "        输入：${CYAN}du -h database${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 du -h database${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" =~ ^du[[:space:]]+-h[[:space:]]+database$ ]] || [[ "$user_cmd" =~ ^du[[:space:]]+database[[:space:]]+-h$ ]]; then
            echo -e "${GREEN}【老王】${NC}看到了吧？database 目录里："
            echo -e "        • ${YELLOW}orders.db${NC} - 150M (最大的文件)"
            echo -e "        • ${YELLOW}users.db${NC} - 100M"
            echo ""
            echo -e "        如果要清理空间，可以考虑压缩或迁移这些大文件！"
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

    echo -e "${GREEN}【老王】${NC}来，我帮你总结一下今天学到的 du 命令："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}核心命令：${NC}du -sh * | sort -hr                              ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【命令详解】${NC}"
    echo ""
    echo -e "  ${CYAN}du${NC}           disk usage - 查看磁盘使用量"
    echo -e "  ${CYAN}-h${NC}           human-readable - 人类可读格式 (K/M/G)"
    echo -e "  ${CYAN}-s${NC}           summary - 只显示汇总，不显示子文件"
    echo -e "  ${CYAN}*${NC}            通配符 - 表示当前目录下所有文件和目录"
    echo -e "  ${CYAN}|${NC}            管道符 - 把前面的输出传给后面的命令"
    echo -e "  ${CYAN}sort -h${NC}      智能排序 - 识别 K/M/G 单位"
    echo -e "  ${CYAN}sort -hr${NC}     反向排序 - 最大的排在最前面"
    echo ""

    echo -e "${YELLOW}【常用命令组合】${NC}"
    echo ""
    echo -e "  ${CYAN}du -sh .${NC}                 查看当前目录总大小"
    echo -e "  ${CYAN}du -sh *${NC}                 查看所有子目录大小"
    echo -e "  ${CYAN}du -sh * | sort -h${NC}       按大小从小到大排序"
    echo -e "  ${CYAN}du -sh * | sort -hr${NC}      按大小从大到小排序"
    echo -e "  ${CYAN}du -h database${NC}            查看 database 目录详情"
    echo ""

    echo -e "${YELLOW}【磁盘清理流程】${NC}"
    echo ""
    echo -e "  ${WHITE}步骤1：${NC}${CYAN}df -h${NC}                查看哪个分区快满了"
    echo -e "  ${WHITE}步骤2：${NC}进入对应目录"
    echo -e "  ${WHITE}步骤3：${NC}${CYAN}du -sh * | sort -hr${NC}  找出最大的目录"
    echo -e "  ${WHITE}步骤4：${NC}${CYAN}du -h <目录>${NC}          深入查看大目录"
    echo -e "  ${WHITE}步骤5：${NC}清理、压缩或迁移大文件"
    echo ""

    echo -e "${YELLOW}【df 命令补充】${NC}"
    echo ""
    echo -e "  ${CYAN}df -h${NC}        查看磁盘分区使用情况（disk free）"
    echo -e "  ${CYAN}df -i${NC}        查看 inode 使用情况"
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
    echo -e "du 命令的英文全称是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} directory usage"
    echo -e "  ${GREEN}[B]${NC} disk usage"
    echo -e "  ${GREEN}[C]${NC} data update"
    echo -e "  ${GREEN}[D]${NC} directory utility"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   du 代表 disk usage，磁盘使用量"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}du -h${NC} 中的 -h 参数代表什么意思？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} help（帮助）"
    echo -e "  ${GREEN}[B]${NC} hidden（隐藏文件）"
    echo -e "  ${GREEN}[C]${NC} human-readable（人类可读）"
    echo -e "  ${GREEN}[D]${NC} header（显示表头）"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   -h 代表 human-readable，以人类可读的格式显示（K/M/G）"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}du -s${NC} 参数的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 显示文件系统信息"
    echo -e "  ${GREEN}[B]${NC} 只显示总计/汇总（summary）"
    echo -e "  ${GREEN}[C]${NC} 显示所有子目录"
    echo -e "  ${GREEN}[D]${NC} 静默模式（silent）"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -s 代表 summary，只显示总计，不显示内部文件"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要将 ${CYAN}du -sh *${NC} 的结果按大小从大到小排序，应该使用哪个命令？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} du -sh * | sort"
    echo -e "  ${GREEN}[B]${NC} du -sh * | sort -n"
    echo -e "  ${GREEN}[C]${NC} du -sh * | sort -hr"
    echo -e "  ${GREEN}[D]${NC} du -sh * | sort -r"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   sort -h 可以识别 K/M/G 单位，-r 表示反向排序"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}df -h${NC} 命令的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 查看文件详情"
    echo -e "  ${GREEN}[B]${NC} 查看目录大小"
    echo -e "  ${GREEN}[C]${NC} 查看磁盘分区使用情况"
    echo -e "  ${GREEN}[D]${NC} 删除文件"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   df 代表 disk free，查看磁盘分区的使用情况"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要查看当前目录的总大小（人类可读格式），应该用什么命令？"
    echo ""
    echo -e "提示：du ______ ."
    echo ""
    echo -ne "请填写空格处的参数（如 -abc）: "
    read -r ans
    ans_clean=$(echo "$ans" | tr -d ' ')
    if [[ "$ans_clean" == "-sh" ]] || [[ "$ans_clean" == "-hs" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 du -sh .${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 -sh（或 -hs）${NC}"
        echo -e "   du -sh . 查看当前目录总大小"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要查看当前目录下所有子目录大小并按从大到小排序，完整命令是？"
    echo ""
    echo -e "du -sh * | ______ -hr"
    echo ""
    echo -ne "请填写空格处的命令: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "sort" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 du -sh * | sort -hr${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 sort${NC}"
        echo -e "   sort -hr 可以智能识别单位并反向排序"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "在磁盘清理场景中，要快速找出当前目录下占用空间最大的 3 个目录，"
    echo -e "应该使用什么命令？"
    echo ""
    echo -e "提示：需要组合 du、sort 和 head 命令"
    echo ""
    echo -ne "请输入完整命令: "
    read -r ans

    clean_ans=$(echo "$ans" | tr -d '"' | tr -d "'" | tr -s ' ')

    if [[ "$clean_ans" =~ du.*-.*sh.*\* ]] && [[ "$clean_ans" =~ sort.*-.*hr ]] && [[ "$clean_ans" =~ head ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：du -sh * | sort -hr | head -3"
        echo -e "或者：du -sh * | sort -hr | head -n 3"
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
        echo -e "${GREEN}║       恭喜过关！你已经掌握了 du 磁盘分析技巧！           ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}不错！以后遇到磁盘告警，你就知道怎么处理了。"
        echo -e "        磁盘管理是运维的基本功，要多练习！"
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
        echo -e "${GREEN}【老王】${NC}没关系，du 命令确实需要多练习。要不要再来一遍？"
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
