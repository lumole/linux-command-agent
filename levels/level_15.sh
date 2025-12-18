#!/bin/bash

#====================================================
# 第15关：日志追踪者 - 学习 tail -f 实时查看日志
# 情景：师傅老王带小白学徒
#====================================================

source "$GAME_DIR/lib/common.sh"

# 创建练习环境
setup_sandbox() {
    SANDBOX="$DATA_DIR/level15_sandbox"
    rm -rf "$SANDBOX"
    mkdir -p "$SANDBOX"
    cd "$SANDBOX"

    # 创建模拟日志文件
    cat > app.log << 'EOF'
2024-01-15 09:00:01 INFO  Application starting...
2024-01-15 09:00:02 INFO  Loading configuration
2024-01-15 09:00:03 INFO  Connecting to database
2024-01-15 09:00:04 INFO  Database connected successfully
2024-01-15 09:00:05 INFO  Starting web server
2024-01-15 09:00:06 INFO  Server listening on port 8080
2024-01-15 09:15:23 WARN  High memory usage detected
2024-01-15 09:30:45 ERROR Connection to Redis failed
2024-01-15 09:30:46 INFO  Retrying Redis connection...
2024-01-15 09:30:47 INFO  Redis reconnected
2024-01-15 10:00:00 INFO  Scheduled task started
2024-01-15 10:00:15 INFO  Scheduled task completed
2024-01-15 10:05:33 ERROR Database query timeout
2024-01-15 10:05:34 WARN  Query took 5000ms
2024-01-15 10:05:35 INFO  Query retry succeeded
2024-01-15 10:10:45 ERROR Connection pool exhausted
2024-01-15 10:10:46 WARN  Scaling up connection pool
2024-01-15 10:15:22 INFO  Daily backup started
2024-01-15 10:15:55 INFO  Daily backup completed
2024-01-15 10:20:33 ERROR File not found: /tmp/cache.dat
EOF

    # 创建另一个日志文件
    cat > error.log << 'EOF'
2024-01-15 09:30:45 ERROR Connection to Redis failed
2024-01-15 10:05:33 ERROR Database query timeout
2024-01-15 10:10:45 ERROR Connection pool exhausted
2024-01-15 10:20:33 ERROR File not found: /tmp/cache.dat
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
    show_level_header 15 "日志追踪者"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 线上故障排查 】                         ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 凌晨三点，值班电话突然响起，线上服务出现异常！"
    echo -e "       你急忙赶到公司，资深运维${GREEN}老王${NC}已经在服务器前忙碌..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}来了？快！用户反馈系统一直报错，需要查日志找原因。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}师傅，日志文件在哪？我用 cat 看一下？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}${RED}千万别用 cat！${NC}这个日志文件有几个 GB 大小，"
    echo -e "        cat 会把整个文件都打印出来，你的终端会卡死！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}那怎么办？日志这么大，怎么看最新的错误信息？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}这时候就要用 ${YELLOW}tail -f${NC} 了！这是运维排查问题的第一利器。"
    echo -e "        ${CYAN}tail${NC} 可以只看文件最后几行，"
    echo -e "        ${CYAN}-f${NC} 参数让它实时跟踪文件变化，新日志一来就能看到。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}听起来很厉害！怎么用？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}来，我手把手教你。学会了这个，以后半夜排查问题就轻松多了。"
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

    echo -e "${GREEN}【老王】${NC}我先创建一个模拟日志文件，方便你练习。"
    echo ""

    setup_sandbox

    echo -e "        练习目录：${CYAN}$SANDBOX${NC}"
    echo -e "        已经创建了 ${YELLOW}app.log${NC} 和 ${YELLOW}error.log${NC}"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第一步：tail 查看最后几行 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第一步：用 tail 查看文件最后几行${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}${CYAN}tail${NC} 命令默认显示文件最后 10 行。"
    echo -e "        试试看：${CYAN}tail app.log${NC}"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        # 空命令跳过
        [[ -z "$user_cmd" ]] && continue

        # 提示命令
        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 tail app.log${NC}"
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
        if [[ "$user_cmd" == *"tail"* ]] && [[ "$user_cmd" == *"app.log"* ]]; then
            echo -e "${GREEN}【老王】${NC}看到了吧？只显示最后 10 行，不会把整个文件都打出来。"
            echo -e "        如果想看更多行，可以用 ${CYAN}tail -n 100 app.log${NC}"
            echo -e "        或者简写成 ${CYAN}tail -100 app.log${NC}"
            echo ""
            break
        fi
    done

    echo -e "${WHITE}(输入 hint 可获取提示，可自由尝试其他命令)${NC}"
    echo ""
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第二步：tail -n 指定行数 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第二步：指定显示行数${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在试试看最后 5 行："
    echo -e "        ${CYAN}tail -5 app.log${NC}"
    echo ""
    echo -e "        ${WHITE}-n${NC} 参数可以指定行数，${CYAN}-5${NC} 是 ${CYAN}-n 5${NC} 的简写。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 tail -5 app.log${NC}"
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

        if [[ "$clean_cmd" == *"tail"* ]] && [[ "$clean_cmd" == *"-"*"5"* ]] && [[ "$clean_cmd" == *"app.log"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}很好！${NC}只显示了最后 5 行。"
            echo -e "        这在查看日志最新错误时非常有用。"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第三步：tail -f 实时跟踪 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第三步：实时跟踪日志 - tail -f 的精髓${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在重点来了！${CYAN}-f${NC} 参数是 ${YELLOW}follow${NC} 的意思，"
    echo -e "        意思是\"跟踪\"文件变化。"
    echo ""

    echo -e "${BLUE}【 你 】${NC}跟踪是什么意思？"
    echo ""

    echo -e "${GREEN}【老王】${NC}就是实时监控文件！当有新内容写入时，自动显示出来。"
    echo -e "        这样你就能看到最新的日志，不用反复执行 tail 命令了。"
    echo ""
    echo -e "        ${WHITE}用法：${NC}"
    echo -e "        ${CYAN}tail -f app.log${NC}          最常用！实时跟踪日志"
    echo -e "        ${CYAN}tail -100f app.log${NC}       先显示最后100行，再实时跟踪"
    echo ""
    echo -e "        ${YELLOW}⚠️ 注意：${NC}tail -f 会一直运行，按 ${CYAN}Ctrl+C${NC} 退出。"
    echo ""

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第四步：配合 grep 过滤 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第四步：配合 grep 过滤关键信息${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}排查问题时，我们通常只关心错误日志。"
    echo -e "        可以用管道配合 ${CYAN}grep${NC} 过滤出 ERROR 行："
    echo ""
    echo -e "        ${CYAN}tail -f app.log | grep ERROR${NC}"
    echo ""
    echo -e "        由于这是练习环境，文件不会实时更新，"
    echo -e "        我们先用 ${CYAN}tail app.log | grep ERROR${NC} 看看效果。"
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 tail app.log | grep ERROR${NC}"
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

        if [[ "$clean_cmd" == *"tail"* ]] && [[ "$clean_cmd" == *"app.log"* ]] && [[ "$clean_cmd" == *"grep"* ]] && [[ "$clean_cmd" == *"ERROR"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}完美！${NC}现在只显示包含 ERROR 的日志行了。"
            echo -e "        在实际工作中，配合 ${CYAN}-f${NC} 参数："
            echo -e "        ${CYAN}tail -f app.log | grep ERROR${NC}"
            echo -e "        就能实时看到所有新出现的错误日志！"
            echo ""
            break
        fi
    done

    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r

    #----- 第五步：实战演练 -----
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第五步：实战演练${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}现在模拟一个实际场景："
    echo -e "        你需要查看 app.log 最后 100 行并实时跟踪新日志。"
    echo ""
    echo -e "        命令应该是：${CYAN}tail -100f app.log${NC}"
    echo ""
    echo -e "        ${WHITE}解释：${NC}"
    echo -e "        ${CYAN}-100f${NC} 等同于 ${CYAN}-n 100 -f${NC}，可以合并写。"
    echo ""
    echo -e "        试着输入这个命令（在练习环境中不会真的进入跟踪模式）："
    echo ""

    while true; do
        echo -ne "${BLUE}[沙盒]${NC} $ "
        read -r user_cmd

        [[ -z "$user_cmd" ]] && continue

        if [[ "$user_cmd" == "hint" || "$user_cmd" == "提示" ]]; then
            echo -e "${YELLOW}提示：输入 tail -100f app.log${NC}"
            continue
        fi

        clean_cmd=$(echo "$user_cmd" | tr -d '"' | tr -d "'")

        # 执行用户命令（但不真的跟踪）
        echo ""
        echo -e "${WHITE}模拟执行：${NC}${CYAN}$user_cmd${NC}"
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo -e "${YELLOW}(在实际环境中，这个命令会持续运行并显示新日志)${NC}"
        echo -e "${YELLOW}(这里为了练习，只显示最后几行)${NC}"
        echo ""
        tail -5 app.log 2>&1
        echo -e "${CYAN}────────────────────────────────────────${NC}"
        echo ""

        if [[ "$clean_cmd" == *"tail"* ]] && [[ "$clean_cmd" == *"100"* ]] && [[ "$clean_cmd" == *"f"* ]] && [[ "$clean_cmd" == *"app.log"* ]]; then
            echo -e "${GREEN}【老王】${NC}${GREEN}非常好！${NC}这就是运维日常用得最多的命令！"
            echo -e "        实际使用时，这个命令会一直运行，"
            echo -e "        每当有新日志写入，就会自动显示出来。"
            echo -e "        按 ${CYAN}Ctrl+C${NC} 可以退出跟踪模式。"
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

    echo -e "${GREEN}【老王】${NC}来，我帮你总结一下今天学到的 tail 命令："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}核心命令：${NC}tail -f 实时查看日志                            ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【基本用法】${NC}"
    echo ""
    echo -e "  ${CYAN}tail app.log${NC}             查看文件最后 10 行（默认）"
    echo -e "  ${CYAN}tail -n 100 app.log${NC}      查看文件最后 100 行"
    echo -e "  ${CYAN}tail -100 app.log${NC}        同上（简写形式）"
    echo -e "  ${CYAN}tail -f app.log${NC}          实时跟踪文件变化（最常用！）"
    echo -e "  ${CYAN}tail -100f app.log${NC}       显示最后100行 + 实时跟踪"
    echo ""

    echo -e "${YELLOW}【参数说明】${NC}"
    echo ""
    echo -e "  ${CYAN}-n <数字>${NC}   指定显示行数"
    echo -e "  ${CYAN}-f${NC}          follow，实时跟踪文件变化"
    echo -e "  ${CYAN}-F${NC}          类似 -f，但文件被删除重建后继续跟踪"
    echo ""

    echo -e "${YELLOW}【常用组合】${NC}"
    echo ""
    echo -e "  ${CYAN}tail -f app.log | grep ERROR${NC}"
    echo -e "      实时查看日志中的错误信息"
    echo ""
    echo -e "  ${CYAN}tail -f app.log | grep -E \"ERROR|WARN\"${NC}"
    echo -e "      同时过滤 ERROR 和 WARN"
    echo ""
    echo -e "  ${CYAN}tail -f /var/log/*.log${NC}"
    echo -e "      同时跟踪多个日志文件"
    echo ""

    echo -e "${YELLOW}【使用场景】${NC}"
    echo ""
    echo -e "  • 排查线上问题时实时查看日志"
    echo -e "  • 监控应用运行状态"
    echo -e "  • 查看部署或启动过程的日志输出"
    echo -e "  • 观察定时任务的执行情况"
    echo ""

    echo -e "${YELLOW}【实用技巧】${NC}"
    echo ""
    echo -e "  ${GREEN}✓${NC} 按 ${CYAN}Ctrl+C${NC} 退出 tail -f"
    echo -e "  ${GREEN}✓${NC} 使用 ${CYAN}less +F${NC} 可以在跟踪时暂停和搜索"
    echo -e "  ${GREEN}✓${NC} 文件很大时千万别用 cat，用 tail 查看最新内容"
    echo -e "  ${GREEN}✓${NC} ${CYAN}head${NC} 命令与 tail 相反，查看文件开头"
    echo ""

    echo -e "${YELLOW}【安全提醒】${NC}"
    echo ""
    echo -e "  ${RED}⚠️  大文件不要用 cat，会卡死终端${NC}"
    echo -e "  ${RED}⚠️  tail -f 会一直运行，记得 Ctrl+C 退出${NC}"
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
    echo -e "${CYAN}tail${NC} 命令默认显示文件的多少行？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 5 行"
    echo -e "  ${GREEN}[B]${NC} 10 行"
    echo -e "  ${GREEN}[C]${NC} 20 行"
    echo -e "  ${GREEN}[D]${NC} 100 行"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   tail 默认显示文件最后 10 行"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目2
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}tail -f${NC} 中的 ${CYAN}-f${NC} 参数是什么意思？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} file（文件）"
    echo -e "  ${GREEN}[B]${NC} fast（快速）"
    echo -e "  ${GREEN}[C]${NC} follow（跟踪）"
    echo -e "  ${GREEN}[D]${NC} filter（过滤）"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   -f 表示 follow，实时跟踪文件变化"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}tail -100f app.log${NC} 的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 显示前 100 行并跟踪"
    echo -e "  ${GREEN}[B]${NC} 显示最后 100 行并实时跟踪"
    echo -e "  ${GREEN}[C]${NC} 每 100 秒刷新一次"
    echo -e "  ${GREEN}[D]${NC} 过滤包含 100 的行"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   -100f 表示显示最后 100 行，然后实时跟踪新内容"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "如何退出 ${CYAN}tail -f${NC} 模式？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} Ctrl+C"
    echo -e "  ${GREEN}[B]${NC} 输入 q"
    echo -e "  ${GREEN}[C]${NC} 输入 exit"
    echo -e "  ${GREEN}[D]${NC} 按 Esc"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "A" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 A${NC}"
        echo -e "   按 Ctrl+C 可以退出 tail -f 模式"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "查看大日志文件时，应该使用什么命令？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} cat（会打印整个文件）"
    echo -e "  ${GREEN}[B]${NC} tail（只看最后几行）"
    echo -e "  ${GREEN}[C]${NC} rm（删除文件）"
    echo -e "  ${GREEN}[D]${NC} cp（复制文件）"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   大文件用 tail 查看最后几行，避免终端卡死"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要查看 app.log 最后 50 行，应该用什么命令？"
    echo ""
    echo -e "提示：tail -____ app.log"
    echo ""
    echo -ne "请填写数字: "
    read -r ans
    ans_clean=$(echo "$ans" | tr -d ' ')
    if [[ "$ans_clean" == "50" ]] || [[ "$ans_clean" == "n50" ]] || [[ "$ans_clean" == "n 50" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 tail -50 app.log${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 50（或 n 50）${NC}"
        echo -e "   完整命令：tail -50 app.log 或 tail -n 50 app.log"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7（填空题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要实时查看日志并只显示 ERROR 行，应该用什么命令？"
    echo ""
    echo -e "tail -f app.log | ______ ERROR"
    echo ""
    echo -ne "请填写空格处的命令: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "grep" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 grep${NC}"
        echo -e "   完整命令：tail -f app.log | grep ERROR"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8（实战题）
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "写出完整命令：查看 app.log 最后 200 行并实时跟踪"
    echo ""
    echo -e "格式：tail -<行数>f <文件名>"
    echo ""
    echo -ne "请输入完整命令: "
    read -r ans

    clean_ans=$(echo "$ans" | tr -d '"' | tr -d "'" | tr -s ' ')

    if [[ "$clean_ans" == *"tail"* ]] && [[ "$clean_ans" == *"200"* ]] && [[ "$clean_ans" == *"f"* ]] && [[ "$clean_ans" == *"app.log"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：tail -200f app.log 或 tail -n 200 -f app.log"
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
        echo -e "${GREEN}║        恭喜过关！你已经掌握了 tail 实时查看日志！        ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${GREEN}【老王】${NC}很好！以后半夜排查问题，tail -f 就是你的得力助手。"
        echo -e "        记住：${CYAN}tail -f app.log | grep ERROR${NC}"
        echo -e "        这个命令能帮你快速定位问题！"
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
        echo -e "${GREEN}【老王】${NC}没关系，tail 命令很重要，多练几次就熟了。要不要再来一遍？"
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
