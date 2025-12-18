#!/bin/bash

#====================================================
# 第7关：打包专家 - 学习 zip/tar 打包文件
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level7_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX/logs/app"
    mkdir -p "$SANDBOX/logs/nginx"
    mkdir -p "$SANDBOX/logs/db"
    cd "$SANDBOX"

    # 创建模拟日志文件
    echo "[2024-10-28 10:00:01] INFO - Application started" > logs/app/app.log
    echo "[2024-10-28 10:01:23] ERROR - Connection timeout" >> logs/app/app.log
    echo "[2024-10-28 10:02:45] WARN - Memory usage high" >> logs/app/app.log

    echo "192.168.1.100 - - [28/Oct/2024:10:00:01] GET /api/users 200" > logs/nginx/access.log
    echo "192.168.1.101 - - [28/Oct/2024:10:00:15] POST /api/login 500" >> logs/nginx/access.log

    echo "[ERROR] 2024-10-28 10:00:30 - Deadlock detected" > logs/db/error.log
    echo "[WARN] 2024-10-28 10:01:15 - Slow query detected" >> logs/db/error.log

    echo "Session data for 2024-10-28" > logs/session.log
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
    show_level_header 7 "打包专家"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 实习第七天 】                           ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 线上系统出现异常，开发需要你把服务器上的日志文件打包发给他们。"
    echo -e "       资深运维工程师${GREEN}老王${NC}正在指导你如何正确打包文件..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}小伙子，开发那边需要我们把日志文件打包发给他们。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}好的师傅！直接打包就行了吧？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}不是那么简单。开发同事用的是 Windows 系统，"
    echo -e "        我们要用 ${YELLOW}zip${NC} 格式，这样他们双击就能解压。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}zip？我只听说过压缩文件，不知道怎么用命令打包..."
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}哈哈，没关系。今天我教你两个打包命令："
    echo -e "        ${YELLOW}zip${NC} - Windows 通用格式，兼容性最好"
    echo -e "        ${YELLOW}tar${NC} - Linux 标准格式，压缩率更高"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}掌握这两个命令，以后文件传输就方便多了！"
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

    echo -e "${GREEN}【老王】${NC}我先给你创建一个练习环境，放一些日志文件进去。"
    echo ""

    setup_sandbox

    echo -e "        练习目录：${CYAN}$SANDBOX${NC}"
    echo -e "        我在里面放了一些模拟的日志文件。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：查看目录结构 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：先看看目录结构${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}先看看目录里有什么。输入 ${CYAN}ls -R logs${NC} 查看目录结构。"
    echo -e "        ${CYAN}-R${NC} 参数表示递归显示所有子目录。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        # 空命令跳过
        [[ -z "$user_cmd" ]] && continue

        # 提示命令
        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 ls -R logs 查看目录结构${NC}"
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
        if [[ "$user_cmd" == *"ls"* ]] && [[ "$user_cmd" == *"logs"* ]]; then
            echo -e "${GREEN}【老王】${NC}看到了吧？有多个目录和文件。"
            echo -e "        • logs/app/ - 应用日志"
            echo -e "        • logs/nginx/ - Web服务器日志"
            echo -e "        • logs/db/ - 数据库日志"
            echo -e "        • logs/session.log - 会话日志"
            echo ""
            break
        fi
    done

    echo -e "${WHITE}(输入 hint 可获取提示，可自由尝试其他命令)${NC}"
    echo ""
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：zip 打包单个文件 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：用 zip 打包单个文件${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}先从最简单的开始 - 打包单个文件。"
    echo ""
    echo -e "        ${WHITE}zip${NC} 命令用于创建压缩包："
    echo ""
    echo -e "        ${CYAN}zip <压缩包名>.zip <文件名>${NC}"
    echo ""
    echo -e "        我们先打包 session.log 这个文件："
    echo ""
    echo -e "        ${CYAN}zip session.zip logs/session.log${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 zip session.zip logs/session.log${NC}"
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
        if [[ -f "session.zip" ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}很好！${NC}压缩包创建成功了。"
            echo -e "        可以看到压缩率信息，这个文件被压缩了。"
            echo ""
            ls -lh session.zip 2>&1
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：zip -r 递归打包目录 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：用 zip -r 递归打包目录${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在问题来了：如果要打包整个目录和所有子目录怎么办？"
    echo ""

    echo -e "${BLUE}【 你 】${NC}直接 zip logs.zip logs/ ？"
    echo ""

    echo -e "${GREEN}【老王】${NC}不够！那样只会打包目录本身，不会包含子目录内容。"
    echo -e "        需要用 ${YELLOW}-r${NC} 参数（recursive，递归）："
    echo ""
    echo -e "        ${CYAN}zip -r logs_backup.zip logs/${NC}"
    echo ""
    echo -e "        这样会把 logs 目录及其所有子目录和文件都打包进去。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 zip -r logs_backup.zip logs/${NC}"
            continue
        fi

        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ -f "logs_backup.zip" ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}完美！${NC}整个目录树都被打包了。"
            echo -e "        所有子目录和文件都在里面。"
            echo ""
            ls -lh logs_backup.zip 2>&1
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：unzip -l 查看压缩包 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：用 unzip -l 查看压缩包内容${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}打包完成后，通常要检查一下有没有打包成功。"
    echo -e "        用 ${CYAN}unzip -l${NC} 可以列出压缩包内容而不解压："
    echo ""
    echo -e "        ${CYAN}unzip -l logs_backup.zip${NC}"
    echo ""
    echo -e "        ${YELLOW}-l${NC} 参数表示 list（列表）。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 unzip -l logs_backup.zip${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$user_cmd" == *"unzip"* ]] && [[ "$user_cmd" == *"-l"* ]]; then
            echo -e "${GREEN}【老王】${NC}看到了吧？可以清楚地看到："
            echo -e "        • 所有文件和目录的列表"
            echo -e "        • 每个文件的原始大小和压缩后大小"
            echo -e "        • 总的压缩率统计"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：unzip 解压文件 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：用 unzip 解压文件${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}解压也很简单。创建一个测试目录，然后解压进去："
    echo ""
    echo -e "        ${CYAN}mkdir restore${NC}"
    echo -e "        ${CYAN}unzip logs_backup.zip -d restore/${NC}"
    echo ""
    echo -e "        ${YELLOW}-d${NC} 参数指定解压到哪个目录。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：先 mkdir restore，然后 unzip logs_backup.zip -d restore/${NC}"
            continue
        fi

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ -d "restore/logs" ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}解压成功！${NC}文件都恢复了。"
            echo ""
            echo "查看一下解压的内容："
            ls -R restore/ 2>&1 | head -20
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第六步：tar 命令对比 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第六步：认识 tar 命令${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}除了 zip，Linux 中还常用 ${YELLOW}tar${NC} 命令打包。"
    echo ""
    echo -e "        ${WHITE}tar 打包并压缩（gzip）：${NC}"
    echo -e "        ${CYAN}tar -czf logs_backup.tar.gz logs/${NC}"
    echo ""
    echo -e "        参数说明："
    echo -e "        ${YELLOW}-c${NC}  create（创建归档）"
    echo -e "        ${YELLOW}-z${NC}  gzip（使用 gzip 压缩）"
    echo -e "        ${YELLOW}-f${NC}  file（指定文件名）"
    echo ""
    echo -e "        试试用 tar 打包同样的目录："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 tar -czf logs_backup.tar.gz logs/${NC}"
            continue
        fi

        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")

        # 执行用户命令
        echo ""
        echo -e "${WHITE}执行结果：${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        eval "$user_cmd" 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ -f "logs_backup.tar.gz" ]]; then
            echo -e "${GREEN}【老王】${NC}好！现在对比一下两种格式的文件大小："
            echo ""
            ls -lh logs_backup.zip logs_backup.tar.gz 2>&1
            echo ""
            echo -e "${YELLOW}总结：${NC}"
            echo -e "• ${GREEN}zip${NC} - Windows 原生支持，兼容性最好"
            echo -e "• ${GREEN}tar.gz${NC} - 压缩率通常更高，Linux 标准格式"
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
    echo -e "${WHITE}│  ${YELLOW}核心命令：${NC}zip -r / unzip / tar -czf / tar -xzf          ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【zip 命令】${NC}"
    echo ""
    echo -e "  ${CYAN}zip file.zip file.txt${NC}           打包单个文件"
    echo -e "  ${CYAN}zip -r dir.zip dirname/${NC}         递归打包目录"
    echo -e "  ${CYAN}unzip -l file.zip${NC}               查看压缩包内容"
    echo -e "  ${CYAN}unzip file.zip -d /path/${NC}        解压到指定目录"
    echo ""

    echo -e "${YELLOW}【tar 命令】${NC}"
    echo ""
    echo -e "  ${CYAN}tar -czf arch.tar.gz dir/${NC}       打包并 gzip 压缩"
    echo -e "  ${CYAN}tar -xzf arch.tar.gz${NC}            解压 tar.gz 文件"
    echo -e "  ${CYAN}tar -tzf arch.tar.gz${NC}            查看 tar.gz 内容"
    echo ""

    echo -e "${YELLOW}【格式选择】${NC}"
    echo ""
    echo -e "  • ${GREEN}zip${NC}     - Windows 用户，兼容性最好"
    echo -e "  • ${GREEN}tar.gz${NC}  - Linux 服务器，压缩率更高"
    echo ""

    echo -e "${YELLOW}【记忆技巧】${NC}"
    echo ""
    echo -e "  • ${CYAN}zip -r${NC}   - ${YELLOW}r${NC}ecursive（递归）"
    echo -e "  • ${CYAN}tar -czf${NC} - ${YELLOW}c${NC}reate + g${YELLOW}z${NC}ip + ${YELLOW}f${NC}ile"
    echo -e "  • ${CYAN}tar -xzf${NC} - e${YELLOW}x${NC}tract + g${YELLOW}z${NC}ip + ${YELLOW}f${NC}ile"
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
    echo -e "zip 命令的 ${CYAN}-r${NC} 参数作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 只读模式"
    echo -e "  ${GREEN}[B]${NC} 删除原文件"
    echo -e "  ${GREEN}[C]${NC} 递归打包子目录"
    echo -e "  ${GREEN}[D]${NC} 重命名文件"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   -r 表示 recursive，递归打包所有子目录和文件"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "以下哪个命令可以查看 zip 文件内容但不解压？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} cat archive.zip"
    echo -e "  ${GREEN}[B]${NC} unzip -l archive.zip"
    echo -e "  ${GREEN}[C]${NC} zip -l archive.zip"
    echo -e "  ${GREEN}[D]${NC} ls archive.zip"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   unzip -l 可以列出压缩包内容而不解压"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "tar -czf archive.tar.gz dir/ 命令中，${CYAN}-z${NC} 参数的作用是？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 只打包不压缩"
    echo -e "  ${GREEN}[B]${NC} 使用 gzip 压缩"
    echo -e "  ${GREEN}[C]${NC} 使用 zip 压缩"
    echo -e "  ${GREEN}[D]${NC} 显示压缩进度"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -z 表示使用 gzip 进行压缩"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "需要给 Windows 用户发送文件，应该选择哪种格式？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} zip 格式，Windows 原生支持"
    echo -e "  ${GREEN}[B]${NC} tar.gz 格式，压缩率更高"
    echo -e "  ${GREEN}[C]${NC} tar.bz2 格式，最安全"
    echo -e "  ${GREEN}[D]${NC} rar 格式，最通用"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "A" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 A${NC}"
        echo -e "   Windows 系统原生支持 zip 格式，双击即可解压"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}tar -xzf${NC} 命令中的 ${CYAN}x${NC} 参数表示什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 创建归档"
    echo -e "  ${GREEN}[B]${NC} 解压归档"
    echo -e "  ${GREEN}[C]${NC} 删除归档"
    echo -e "  ${GREEN}[D]${NC} 查看归档"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -x 表示 extract，即解压归档文件"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要递归打包 project 目录为 project.zip，应该用什么命令？"
    echo ""
    echo -e "提示：zip ______ project.zip project/"
    echo ""
    echo -ne "请填写空格处的参数: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "-r" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 zip -r project.zip project/${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 -r${NC}"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要解压 backup.zip 到 /tmp/restore 目录，应该用什么参数？"
    echo ""
    echo -e "unzip backup.zip ______ /tmp/restore"
    echo ""
    echo -ne "请填写空格处的参数: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "-d" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 -d${NC}"
        echo -e "   -d 参数指定解压的目标目录"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出完整命令：用 tar 打包并压缩 logs 目录为 ${YELLOW}logs.tar.gz${NC}"
    echo ""
    echo -e "提示：使用 -czf 参数"
    echo ""
    echo -ne "请输入完整命令: "
    read -r ans

    clean_ans=$(echo "$ans" | tr -d '"' | tr -d "'" | tr -s ' ')

    if [[ "$clean_ans" == *"tar"* ]] && [[ "$clean_ans" == *"-"*"c"* ]] && [[ "$clean_ans" == *"z"* ]] && [[ "$clean_ans" == *"f"* ]] && [[ "$clean_ans" == *"logs.tar.gz"* ]] && [[ "$clean_ans" == *"logs"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：tar -czf logs.tar.gz logs/"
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
        echo -e "${GREEN}║     🎉  恭喜过关！你已经掌握了文件打包技巧！            ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}不错嘛！zip 和 tar 都学会了，以后文件传输就方便了。"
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
        echo -e "${GREEN}【老王】${NC}没关系，打包命令确实需要多练习。要不要再来一遍？"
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
