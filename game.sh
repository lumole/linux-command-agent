#!/bin/bash

#====================================================
#  Linux 命令特工 - 闯关学习游戏
#  让你在有趣的场景中掌握实用的 Linux 命令
#====================================================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# 游戏目录
GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LEVELS_DIR="$GAME_DIR/levels"
DATA_DIR="$GAME_DIR/data"
SAVE_FILE="$GAME_DIR/.progress"

# 初始化进度文件
init_progress() {
    if [[ ! -f "$SAVE_FILE" ]]; then
        echo "current_level=1" > "$SAVE_FILE"
        echo "completed_levels=" >> "$SAVE_FILE"
        echo "total_score=0" >> "$SAVE_FILE"
    fi
    source "$SAVE_FILE"
}

# 保存进度
save_progress() {
    echo "current_level=$current_level" > "$SAVE_FILE"
    echo "completed_levels=$completed_levels" >> "$SAVE_FILE"
    echo "total_score=$total_score" >> "$SAVE_FILE"
}

# 清屏并显示标题
show_header() {
    clear
    echo -e "${CYAN}"
    cat << "EOF"
    ╔═══════════════════════════════════════════════════════════════╗
    ║                                                               ║
    ║     ██╗     ██╗███╗   ██╗██╗   ██╗██╗  ██╗                   ║
    ║     ██║     ██║████╗  ██║██║   ██║╚██╗██╔╝                   ║
    ║     ██║     ██║██╔██╗ ██║██║   ██║ ╚███╔╝                    ║
    ║     ██║     ██║██║╚██╗██║██║   ██║ ██╔██╗                    ║
    ║     ███████╗██║██║ ╚████║╚██████╔╝██╔╝ ██╗                   ║
    ║     ╚══════╝╚═╝╚═╝  ╚═══╝ ╚═════╝ ╚═╝  ╚═╝                   ║
    ║                                                               ║
    ║              🕵️  命 令 特 工  🕵️                              ║
    ║                                                               ║
    ║         在实战场景中掌握 Linux 命令技巧                       ║
    ╚═══════════════════════════════════════════════════════════════╝
EOF
    echo -e "${NC}"
}

# 显示主菜单
show_menu() {
    echo -e "\n${WHITE}════════════════════════════════════════${NC}"
    echo -e "${YELLOW}  当前进度: 第 ${current_level} 关 | 总分: ${total_score} 分${NC}"
    echo -e "${WHITE}════════════════════════════════════════${NC}\n"

    echo -e "  ${GREEN}[1]${NC} 🎮 开始/继续闯关"
    echo -e "  ${GREEN}[2]${NC} 📚 选择关卡"
    echo -e "  ${GREEN}[3]${NC} 📖 命令手册"
    echo -e "  ${GREEN}[4]${NC} 🏆 成就系统"
    echo -e "  ${GREEN}[5]${NC} 🔄 重置进度"
    echo -e "  ${GREEN}[0]${NC} 🚪 退出游戏"
    echo ""
    echo -ne "${CYAN}请选择 [0-5]: ${NC}"
}

# 显示关卡列表
show_levels() {
    show_header
    echo -e "\n${WHITE}═══════════════ 关卡列表 ═══════════════${NC}\n"

    local levels=(
        "1|文件清理大师|学习 xargs 批量删除文件"
        "2|文件统计专家|学习 wc 统计文件数量"
        "3|连接监控员|学习查看 SSH 连接数"
        "4|配置侦探|学习 grep 过滤配置文件"
        "5|日志分析师|学习 journalctl 查看日志"
        "6|磁盘管理员|学习 du 查看目录大小"
        "7|打包专家|学习 zip 打包文件"
        "8|环境配置师|学习配置 JDK 环境变量"
        "9|资源监控员|学习 ulimit 和文件描述符"
        "10|进程侦探|学习 lsof 查看进程文件"
        "11|防火墙守卫|学习 firewall-cmd 命令"
        "12|传输特工|学习 sftp 文件传输"
        "13|端口猎人|学习查看端口占用"
        "14|网络监视器|学习实时监控网络"
        "15|日志追踪者|学习 tail 实时查看日志"
        "16|终极挑战|综合运用所有命令"
    )

    for level_info in "${levels[@]}"; do
        IFS='|' read -r num name desc <<< "$level_info"
        if [[ ",$completed_levels," == *",$num,"* ]]; then
            echo -e "  ${GREEN}[${num}]${NC} ✅ ${name} - ${desc}"
        else
            echo -e "  ${YELLOW}[${num}]${NC} 🔓 ${name} - ${desc}"
        fi
    done

    echo -e "\n${WHITE}════════════════════════════════════════${NC}"
    echo -ne "${CYAN}输入关卡编号开始学习 (0返回): ${NC}"
    read -r choice

    if [[ "$choice" =~ ^[0-9]+$ ]] && [[ "$choice" -ge 1 ]] && [[ "$choice" -le 16 ]]; then
        run_level "$choice"
    fi
}

# 显示命令手册
show_manual() {
    show_header
    echo -e "\n${WHITE}═══════════════ 命令手册 ═══════════════${NC}\n"

    echo -e "${YELLOW}【文件操作类】${NC}"
    echo -e "  ${GREEN}xargs${NC}   - 构建并执行命令行"
    echo -e "  ${GREEN}wc${NC}      - 统计行数/字数/字节数"
    echo -e "  ${GREEN}du${NC}      - 查看目录/文件大小"
    echo -e "  ${GREEN}zip${NC}     - 打包压缩文件"

    echo -e "\n${YELLOW}【系统监控类】${NC}"
    echo -e "  ${GREEN}netstat${NC} - 网络连接统计"
    echo -e "  ${GREEN}ps${NC}      - 进程状态"
    echo -e "  ${GREEN}lsof${NC}    - 列出打开的文件"
    echo -e "  ${GREEN}ulimit${NC}  - 资源限制设置"

    echo -e "\n${YELLOW}【网络安全类】${NC}"
    echo -e "  ${GREEN}grep${NC}    - 文本搜索过滤"
    echo -e "  ${GREEN}firewall-cmd${NC} - 防火墙管理"
    echo -e "  ${GREEN}sftp${NC}    - 安全文件传输"

    echo -e "\n${YELLOW}【日志查看类】${NC}"
    echo -e "  ${GREEN}journalctl${NC} - 系统日志查看"
    echo -e "  ${GREEN}tail${NC}    - 查看文件末尾/实时跟踪"
    echo -e "  ${GREEN}watch${NC}   - 周期性执行命令"

    echo -e "\n${WHITE}════════════════════════════════════════${NC}"
    echo -ne "${CYAN}按回车键返回...${NC}"
    read -r
}

# 显示成就系统
show_achievements() {
    show_header
    echo -e "\n${WHITE}═══════════════ 成就系统 ═══════════════${NC}\n"

    local completed_count
    completed_count=$(echo "$completed_levels" | tr ',' '\n' | grep -c '[0-9]' 2>/dev/null || echo 0)

    # 成就列表
    echo -e "${YELLOW}【学习成就】${NC}"
    [[ $completed_count -ge 1 ]] && echo -e "  ✅ ${GREEN}初出茅庐${NC} - 完成第一关" || echo -e "  ⬜ 初出茅庐 - 完成第一关"
    [[ $completed_count -ge 5 ]] && echo -e "  ✅ ${GREEN}小有所成${NC} - 完成5个关卡" || echo -e "  ⬜ 小有所成 - 完成5个关卡"
    [[ $completed_count -ge 10 ]] && echo -e "  ✅ ${GREEN}技艺精湛${NC} - 完成10个关卡" || echo -e "  ⬜ 技艺精湛 - 完成10个关卡"
    [[ $completed_count -ge 16 ]] && echo -e "  ✅ ${GREEN}命令大师${NC} - 完成全部关卡" || echo -e "  ⬜ 命令大师 - 完成全部关卡"

    echo -e "\n${YELLOW}【分数成就】${NC}"
    [[ $total_score -ge 100 ]] && echo -e "  ✅ ${GREEN}百分达人${NC} - 累计100分" || echo -e "  ⬜ 百分达人 - 累计100分"
    [[ $total_score -ge 500 ]] && echo -e "  ✅ ${GREEN}分数猎人${NC} - 累计500分" || echo -e "  ⬜ 分数猎人 - 累计500分"
    [[ $total_score -ge 1000 ]] && echo -e "  ✅ ${GREEN}千分王者${NC} - 累计1000分" || echo -e "  ⬜ 千分王者 - 累计1000分"

    echo -e "\n${WHITE}════════════════════════════════════════${NC}"
    echo -e "${CYAN}已完成关卡: ${completed_count}/16 | 总分: ${total_score}${NC}"
    echo -ne "\n${CYAN}按回车键返回...${NC}"
    read -r
}

# 重置进度
reset_progress() {
    echo -e "\n${RED}确定要重置所有进度吗？这将清除所有成就和分数！${NC}"
    echo -ne "${YELLOW}输入 'yes' 确认: ${NC}"
    read -r confirm
    if [[ "$confirm" == "yes" ]]; then
        current_level=1
        completed_levels=""
        total_score=0
        save_progress
        echo -e "${GREEN}进度已重置！${NC}"
        sleep 1
    else
        echo -e "${CYAN}已取消重置。${NC}"
        sleep 1
    fi
}

# 运行关卡
run_level() {
    local level_num=$1
    local level_script="$LEVELS_DIR/level_${level_num}.sh"

    if [[ -f "$level_script" ]]; then
        source "$level_script"
        local result=$?

        if [[ $result -eq 0 ]]; then
            # 关卡完成
            if [[ ",$completed_levels," != *",$level_num,"* ]]; then
                if [[ -z "$completed_levels" ]]; then
                    completed_levels="$level_num"
                else
                    completed_levels="$completed_levels,$level_num"
                fi
                total_score=$((total_score + 50))
            fi

            # 解锁下一关
            if [[ $level_num -ge $current_level ]]; then
                current_level=$((level_num + 1))
            fi

            save_progress
        fi
    else
        echo -e "${RED}关卡文件不存在: $level_script${NC}"
        sleep 2
    fi
}

# 主函数
main() {
    init_progress

    while true; do
        show_header
        show_menu
        read -r choice

        case $choice in
            1)
                run_level "$current_level"
                ;;
            2)
                show_levels
                ;;
            3)
                show_manual
                ;;
            4)
                show_achievements
                ;;
            5)
                reset_progress
                ;;
            0)
                echo -e "\n${GREEN}感谢游玩 Linux 命令特工！再见！${NC}\n"
                exit 0
                ;;
            *)
                echo -e "${RED}无效选择，请重试。${NC}"
                sleep 1
                ;;
        esac
    done
}

# 启动游戏
main
