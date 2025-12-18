#!/bin/bash

#====================================================
# 第16关：终极挑战 - 综合运用所有命令
# 情景：师傅老王的最终考核
#====================================================

source "$GAME_DIR/lib/common.sh"

#====================================================
# 第一部分：场景引入
#====================================================
scene_intro() {
    show_level_header 16 "终极挑战"

    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 毕业考核 】                             ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${YELLOW}[场景]${NC} 经过前面 15 关的学习，你已经掌握了很多实用的 Linux 命令。"
    echo -e "       今天，师傅${GREEN}老王${NC}要对你进行最终考核..."
    echo ""

    sleep 1
    echo -ne "${CYAN}按回车键继续...${NC}"
    read -r
    clear

    # 对话开始
    echo ""
    echo -e "${GREEN}【老王】${NC}小伙子，这段时间学得怎么样？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}感觉学到了不少东西！每个命令都挺有用的。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}是吗？那今天我来考考你，看看是不是真的掌握了。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}没问题师傅！我准备好了。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}这次考核分为两部分："
    echo -e "        第一部分是${YELLOW}综合复习${NC}，我带你快速回顾一下所有命令；"
    echo -e "        第二部分是${YELLOW}终极测验${NC}，一共 10 道题，答对 6 道就算通过。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}好的，我会努力的！"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}放轻松，这些你都学过。我相信你能过关！"
    echo ""
    echo -ne "${CYAN}[按任意键开始综合复习]${NC}"
    read -rsn1
    echo ""
}

#====================================================
# 第二部分：综合复习（替代teaching_phase）
#====================================================
teaching_phase() {
    clear
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 综合复习 】                             ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}来，我带你快速过一遍前面学的所有内容。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    # 第1-5关回顾
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第 1-5 关回顾：文件操作基础${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}还记得第一天吗？我教你用 ${CYAN}xargs${NC} 批量删除文件。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 1 关 - xargs 批量删除：${NC}"
    echo -e "        ${CYAN}ls | grep \"关键词\" | xargs -n 10 rm -f${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 2 关 - wc 统计文件：${NC}"
    echo -e "        ${CYAN}ll | wc -l${NC}  统计文件数量"
    echo -e "        ${CYAN}wc -l file${NC}  统计文件行数"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 3 关 - du 查看磁盘：${NC}"
    echo -e "        ${CYAN}du -sh /path${NC}         查看目录大小"
    echo -e "        ${CYAN}du -h --max-depth=1${NC}  查看子目录大小"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 4 关 - grep 多级过滤：${NC}"
    echo -e "        ${CYAN}grep -i MaxSessions /etc/ssh/sshd_config | grep -v ^#${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 5 关 - ulimit 系统限制：${NC}"
    echo -e "        ${CYAN}ulimit -n${NC}        查看文件描述符限制"
    echo -e "        ${CYAN}ulimit -a${NC}        查看所有限制"
    echo ""
    echo -ne "${CYAN}按回车继续下一部分...${NC}"
    read -r

    # 第6-10关回顾
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第 6-10 关回顾：系统监控与网络${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}然后你学会了怎么查看进程打开的文件。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 6 关 - lsof 查看进程文件：${NC}"
    echo -e "        ${CYAN}lsof -p PID | wc -l${NC}  统计进程打开的文件数"
    echo -e "        ${CYAN}lsof -i :8080${NC}        查看端口占用"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 7 关 - tail 实时日志：${NC}"
    echo -e "        ${CYAN}tail -100f app.log${NC}   实时查看日志（最后100行）"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 8 关 - firewall-cmd 防火墙：${NC}"
    echo -e "        ${CYAN}firewall-cmd --permanent --add-port=3306/tcp${NC}"
    echo -e "        ${CYAN}firewall-cmd --reload${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 9 关 - journalctl 系统日志：${NC}"
    echo -e "        ${CYAN}journalctl -u sshd -n 100${NC}  查看服务日志"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 10 关 - netstat 网络监控：${NC}"
    echo -e "        ${CYAN}netstat -tunlp${NC}             查看所有监听端口"
    echo -e "        ${CYAN}netstat | grep ssh | wc -l${NC} 统计SSH连接数"
    echo ""
    echo -ne "${CYAN}按回车继续下一部分...${NC}"
    read -r

    # 第11-15关回顾
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  第 11-15 关回顾：高级技巧${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}最后几关学的都是进阶技巧。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 11 关 - zip 压缩打包：${NC}"
    echo -e "        ${CYAN}zip -r backup.zip 2024-11/${NC}  打包目录"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 12 关 - watch 实时监控：${NC}"
    echo -e "        ${CYAN}watch -n 1 \"lsof -i | grep ESTABLISHED\"${NC}"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 13 关 - awk 列提取：${NC}"
    echo -e "        ${CYAN}netstat -tunlp | awk '{print \$4}'${NC}  提取第4列"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 14 关 - sftp 文件传输：${NC}"
    echo -e "        ${CYAN}sftp user@host${NC}  连接服务器"
    echo -e "        ${CYAN}put / get${NC}       上传/下载文件"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${WHITE}第 15 关 - sed 文本替换：${NC}"
    echo -e "        ${CYAN}sed 's/old/new/g' file${NC}  替换文本"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo ""
    echo -e "${GREEN}【老王】${NC}这些就是你学过的全部内容。怎么样，都还记得吗？"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${BLUE}【 你 】${NC}嗯！都还有印象。"
    echo ""
    echo -ne "${WHITE}[按任意键继续]${NC}"
    read -rsn1
    echo -ne "\r                  \r"

    echo -e "${GREEN}【老王】${NC}很好！那现在我们看看知识总结，然后就开始考试。"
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

    echo -e "${GREEN}【老王】${NC}我给你总结一下这 15 关学到的所有命令："
    echo ""

    echo -e "${WHITE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${WHITE}│  ${YELLOW}Linux 实用命令速查表${NC}                                      ${WHITE}│${NC}"
    echo -e "${WHITE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    echo -e "${YELLOW}【文件操作】${NC}"
    echo ""
    echo -e "  ${CYAN}ls | grep xxx | xargs -n 10 rm -f${NC}"
    echo -e "    批量删除包含关键词的文件"
    echo ""
    echo -e "  ${CYAN}ll | wc -l${NC}"
    echo -e "    统计目录中的文件数量"
    echo ""
    echo -e "  ${CYAN}du -sh /path${NC}"
    echo -e "    查看目录大小（人类可读格式）"
    echo ""
    echo -e "  ${CYAN}du -h --max-depth=1 | sort -hr${NC}"
    echo -e "    查看各子目录大小并排序"
    echo ""
    echo -e "  ${CYAN}zip -r backup.zip dir/${NC}"
    echo -e "    打包压缩目录"
    echo ""

    echo -e "${YELLOW}【文本处理】${NC}"
    echo ""
    echo -e "  ${CYAN}grep -i keyword file | grep -v ^#${NC}"
    echo -e "    搜索关键词并排除注释行"
    echo ""
    echo -e "  ${CYAN}awk '{print \$N}' file${NC}"
    echo -e "    提取文件的第 N 列"
    echo ""
    echo -e "  ${CYAN}sed 's/old/new/g' file${NC}"
    echo -e "    替换文件中的文本"
    echo ""

    echo -e "${YELLOW}【系统监控】${NC}"
    echo ""
    echo -e "  ${CYAN}ulimit -n${NC}"
    echo -e "    查看文件描述符限制"
    echo ""
    echo -e "  ${CYAN}lsof -p PID | wc -l${NC}"
    echo -e "    统计进程打开的文件数"
    echo ""
    echo -e "  ${CYAN}lsof -i :8080${NC}"
    echo -e "    查看端口占用情况"
    echo ""
    echo -e "  ${CYAN}watch -n 1 \"command\"${NC}"
    echo -e "    每秒执行一次命令，实时监控"
    echo ""

    echo -e "${YELLOW}【网络诊断】${NC}"
    echo ""
    echo -e "  ${CYAN}netstat -tunlp${NC}"
    echo -e "    查看所有监听端口"
    echo ""
    echo -e "  ${CYAN}netstat | grep ssh | wc -l${NC}"
    echo -e "    统计 SSH 连接数"
    echo ""
    echo -e "  ${CYAN}firewall-cmd --permanent --add-port=3306/tcp${NC}"
    echo -e "    永久开放端口"
    echo ""

    echo -e "${YELLOW}【日志查看】${NC}"
    echo ""
    echo -e "  ${CYAN}tail -100f app.log${NC}"
    echo -e "    实时查看日志文件"
    echo ""
    echo -e "  ${CYAN}journalctl -u sshd -n 100${NC}"
    echo -e "    查看服务的系统日志"
    echo ""

    echo -e "${YELLOW}【文件传输】${NC}"
    echo ""
    echo -e "  ${CYAN}sftp user@host${NC}"
    echo -e "    连接 SFTP 服务器"
    echo ""
    echo -e "  ${CYAN}put local_file${NC} / ${CYAN}get remote_file${NC}"
    echo -e "    上传/下载文件"
    echo ""

    echo -ne "${CYAN}按回车键进入终极测验...${NC}"
    read -r
}

#====================================================
# 第四部分：综合练习（10道题，6道及格）
#====================================================
practice_quiz() {
    clear
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 终极测验 】                             ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${GREEN}【老王】${NC}好，现在开始正式考核。"
    echo -e "        一共 10 道题，答对 6 道以上就算通过！"
    echo -e "        题目会涵盖所有 15 关的内容，加油！"
    echo ""

    echo -ne "${CYAN}按回车键开始答题...${NC}"
    read -r

    local score=0
    local total=10

    # 题目1 - 第1关
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 1 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "在命令 ${CYAN}ls | grep \"temp\" | xargs -n 10 rm -f${NC} 中，"
    echo -e "${CYAN}xargs${NC} 的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 显示文件内容"
    echo -e "  ${GREEN}[B]${NC} 将输入转换为命令的参数"
    echo -e "  ${GREEN}[C]${NC} 过滤文件名"
    echo -e "  ${GREEN}[D]${NC} 删除文件"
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

    # 题目2 - 第2关
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 2 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要统计当前目录有多少个文件，应该用哪个命令？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} ls -l"
    echo -e "  ${GREEN}[B]${NC} ll | wc -l"
    echo -e "  ${GREEN}[C]${NC} du -sh"
    echo -e "  ${GREEN}[D]${NC} grep -c"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   ll | wc -l 可以统计文件数量"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目3 - 第3关
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 3 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "${CYAN}du -sh /var/log${NC} 命令的作用是什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 删除 /var/log 目录"
    echo -e "  ${GREEN}[B]${NC} 查看 /var/log 目录的总大小"
    echo -e "  ${GREEN}[C]${NC} 列出 /var/log 的所有文件"
    echo -e "  ${GREEN}[D]${NC} 备份 /var/log 目录"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   du -sh 查看目录大小，-s 总计，-h 人类可读"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目4 - 第4关
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 4 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要从配置文件中搜索 ${YELLOW}Port${NC} 关键词并排除注释行，"
    echo -e "应该用什么命令？"
    echo ""
    echo -e "grep -i Port /etc/ssh/sshd_config | ______ -v ^#"
    echo ""
    echo -ne "请填写空格处的命令: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "grep" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 grep${NC}"
        echo -e "   使用 grep -v ^# 排除以 # 开头的注释行"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目5 - 第5关
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 5 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "当程序报错 \"Too many open files\" 时，应该检查什么？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} 磁盘空间"
    echo -e "  ${GREEN}[B]${NC} 内存使用"
    echo -e "  ${GREEN}[C]${NC} 文件描述符限制（ulimit -n）"
    echo -e "  ${GREEN}[D]${NC} CPU 使用率"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "C" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 C${NC}"
        echo -e "   ulimit -n 查看和设置文件描述符限制"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目6 - 第6关+第7关
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 6 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要查看 8080 端口被哪个进程占用，应该用什么命令？"
    echo ""
    echo -e "提示：______ -i :8080"
    echo ""
    echo -ne "请填写空格处的命令: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "lsof" ]]; then
        echo -e "${GREEN}✅ 正确！完整命令是 lsof -i :8080${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 lsof${NC}"
        echo -e "   lsof -i :端口号 可以查看端口占用"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目7 - 第8关+第9关
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 7 题（实战题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要永久开放防火墙的 3306 端口，需要执行哪两条命令？"
    echo ""
    echo -e "第一条：添加端口规则（包含 --permanent）"
    echo -ne "${CYAN}命令1: ${NC}"
    read -r ans1
    echo ""
    echo -e "第二条：重载防火墙配置"
    echo -ne "${CYAN}命令2: ${NC}"
    read -r ans2

    clean_ans1=$(echo "$ans1" | tr -d '"' | tr -d "'")
    clean_ans2=$(echo "$ans2" | tr -d '"' | tr -d "'")

    if [[ "$clean_ans1" == *"firewall-cmd"* ]] && [[ "$clean_ans1" == *"--permanent"* ]] && [[ "$clean_ans1" == *"--add-port"* ]] && [[ "$clean_ans1" == *"3306"* ]] && [[ "$clean_ans2" == *"firewall-cmd"* ]] && [[ "$clean_ans2" == *"--reload"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案："
        echo -e "  firewall-cmd --permanent --add-port=3306/tcp"
        echo -e "  firewall-cmd --reload"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目8 - 第11关+第12关
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 8 题（选择题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要每 2 秒刷新一次网络连接状态，应该用哪个命令？"
    echo ""
    echo -e "  ${GREEN}[A]${NC} tail -2f netstat"
    echo -e "  ${GREEN}[B]${NC} watch -n 2 \"netstat -tunlp\""
    echo -e "  ${GREEN}[C]${NC} grep -n 2 netstat"
    echo -e "  ${GREEN}[D]${NC} netstat -2"
    echo ""
    echo -ne "请选择 (A/B/C/D): "
    read -r ans
    ans_upper=$(echo "$ans" | tr '[:lower:]' '[:upper:]')
    if [[ "$ans_upper" == "B" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。正确答案是 B${NC}"
        echo -e "   watch -n 秒数 \"命令\" 可以定时重复执行命令"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目9 - 第13关
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 9 题（填空题）━━━━━━━━━${NC}"
    echo ""
    echo -e "要从 ${CYAN}netstat -tunlp${NC} 的输出中提取第 4 列（本地地址），"
    echo -e "应该用什么命令？"
    echo ""
    echo -e "netstat -tunlp | ______ '{print \$4}'"
    echo ""
    echo -ne "请填写空格处的命令: "
    read -r ans
    ans_lower=$(echo "$ans" | tr '[:upper:]' '[:lower:]')
    if [[ "$ans_lower" == "awk" ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误。答案是 awk${NC}"
        echo -e "   awk '{print \$N}' 可以提取第 N 列"
    fi
    echo ""
    echo -ne "${CYAN}按回车继续...${NC}"
    read -r

    # 题目10 - 综合实战
    clear
    echo -e "${YELLOW}━━━━━━━━━ 第 10 题（综合实战）━━━━━━━━━${NC}"
    echo ""
    echo -e "【综合场景】"
    echo -e "服务器上有大量日志文件，你需要："
    echo -e "1. 找出所有包含 ${YELLOW}error_2024${NC} 的日志文件"
    echo -e "2. 批量删除这些文件"
    echo ""
    echo -e "请写出完整的命令（格式：ls | grep xxx | xargs ...）"
    echo ""
    echo -ne "${CYAN}你的答案: ${NC}"
    read -r ans

    clean_ans=$(echo "$ans" | tr -d '"' | tr -d "'" | tr -s ' ')

    if [[ "$clean_ans" == *"ls"* ]] && [[ "$clean_ans" == *"grep"* ]] && [[ "$clean_ans" == *"error_2024"* ]] && [[ "$clean_ans" == *"xargs"* ]] && [[ "$clean_ans" == *"rm"* ]]; then
        echo -e "${GREEN}✅ 正确！${NC}"
        ((score++))
    else
        echo -e "${RED}❌ 错误${NC}"
        echo -e "参考答案：ls | grep \"error_2024\" | xargs -n 10 rm -f"
    fi
    echo ""
    echo -ne "${CYAN}按回车查看成绩...${NC}"
    read -r

    # 显示成绩
    clear
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    【 考核成绩 】                             ${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "        答对题数：${YELLOW}$score${NC} / $total"
    echo ""

    if [[ $score -ge 6 ]]; then
        echo -e "${GREEN}╔═══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}║     🎉  恭喜通过！你已经完成了所有 16 关的学习！         ║${NC}"
        echo -e "${GREEN}║                                                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""

        echo -e "${GREEN}【老王】${NC}小伙子，干得漂亮！这段时间你进步很大啊。"
        echo ""
        echo -ne "${WHITE}[按任意键继续]${NC}"
        read -rsn1
        echo -ne "\r                  \r"

        echo -e "${BLUE}【 你 】${NC}谢谢师傅！这些命令确实很实用。"
        echo ""
        echo -ne "${WHITE}[按任意键继续]${NC}"
        read -rsn1
        echo -ne "\r                  \r"

        echo -e "${GREEN}【老王】${NC}从今天起，你就是独当一面的运维工程师了！"
        echo -e "        记住，Linux 命令千千万，关键是要多实践。"
        echo ""
        echo -ne "${WHITE}[按任意键继续]${NC}"
        read -rsn1
        echo -ne "\r                  \r"

        echo -e "${GREEN}【老王】${NC}遇到问题不要慌，善用 ${CYAN}man${NC} 命令查手册，"
        echo -e "        多用 ${CYAN}--help${NC} 看帮助，慢慢你就能成为高手！"
        echo ""
        echo -ne "${WHITE}[按任意键继续]${NC}"
        read -rsn1
        echo -ne "\r                  \r"

        echo -e "${BLUE}【 你 】${NC}我会继续努力的！"
        echo ""
        echo -ne "${WHITE}[按任意键继续]${NC}"
        read -rsn1
        echo -ne "\r                  \r"

        echo -e "${GREEN}【老王】${NC}好！那我们一起干杯，庆祝你顺利毕业！"
        echo ""
        echo ""
        echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
        echo -e "${CYAN}                  🎊 恭喜你完成全部课程！ 🎊                  ${NC}"
        echo -e "${CYAN}                                                               ${NC}"
        echo -e "${CYAN}           你已经掌握了 15+ 个实用 Linux 命令                 ${NC}"
        echo -e "${CYAN}         从此刻起，你就是一名合格的运维工程师！               ${NC}"
        echo -e "${CYAN}                                                               ${NC}"
        echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
        echo ""

        echo -ne "${CYAN}按回车键返回主菜单...${NC}"
        read -r
        return 0
    else
        echo -e "${YELLOW}╔═══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${YELLOW}║                                                           ║${NC}"
        echo -e "${YELLOW}║     📖  还需要再复习一下，建议重新学习相关关卡           ║${NC}"
        echo -e "${YELLOW}║                                                           ║${NC}"
        echo -e "${YELLOW}╚═══════════════════════════════════════════════════════════╝${NC}"
        echo ""

        echo -e "${GREEN}【老王】${NC}没关系，这是最难的一关。你可以："
        echo ""
        echo -e "  ${GREEN}[1]${NC} 重新参加考核"
        echo -e "  ${GREEN}[2]${NC} 回去复习前面的关卡"
        echo -e "  ${GREEN}[3]${NC} 返回主菜单"
        echo ""
        echo -ne "请选择: "
        read -r choice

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
