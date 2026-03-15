#!/bin/bash
# Мой экзаменационный стенд - ИСПРАВЛЕННАЯ ВЕРСИЯ

# ========== ССЫЛКИ НА ОБРАЗЫ - ВСТАВЬТЕ СВОИ ЗНАЧЕНИЯ ==========
# ISP: Стартовый набор (Starterkit) jeos-systemd (p11)
ISO_ISP="https://disk.yandex.ru/d/WHdIBzZls5HZtQ/Alt-JeOS-p10.qcow2"

# FW-HQ: Ideco NGFW Novum 21
ISO_FW_HQ="https://disk.yandex.ru/d/WHdIBzZls5HZtQ/Ideco-NGFW-19_20G.qcow2"

# RTR-BR и RTR-COD: EcoRouterOS не ниже jasmine
ISO_ROUTER="https://disk.yandex.ru/d/WHdIBzZls5HZtQ/EcoRouter.qcow2"

# FW-BR: ViPNet xFirewall xF-VA
ISO_FW_BR="https://disk.yandex.ru/d/WHdIBzZls5HZtQ/Ideco-NGFW-19_20G.qcow2"

# SRV-HQ, SRV-BR, SW-COD, HA1-COD, HA2-COD, SRV1-COD, SRV2-COD, SRV3-COD: Альт Сервер 11
ISO_ALT_SERVER="https://disk.yandex.ru/d/WHdIBzZls5HZtQ/Alt-SRV_11.1.qcow2"

# ADM-HQ, CLI-HQ, CLI-BR: Альт Рабочая станция 11
ISO_ALT_WORKSTATION="https://disk.yandex.ru/d/WHdIBzZls5HZtQ/Alt-Workstation_10.1.qcow2"

# OUT-CLI: Симпли Линукс 11
ISO_SIMPly="https://download.basealt.ru/pub/distributions/ALTLinux/p11/images/simply/x86_64/slinux-11.1-x86_64.iso
# ===============================================================

echo "Скачиваю основной скрипт..."
curl -sOL "https://raw.githubusercontent.com/PavelAF/PVE-ASDaC-BASH/main/PVE-ASDaC-BASH.sh"
chmod +x PVE-ASDaC-BASH.sh

# Создание конфигурационного файла
cat > exam-config.conf << 'EOF'
#!/bin/bash
# Конфигурация экзаменационного стенда с конкретными ОС

# Базовые настройки
config_base[start_vmid]=300
config_base[def_pool_name]='EXAM_{0}'
config_base[pool_desc]='Экзаменационный стенд #{0}'
config_base[def_access_user_name]='Student{0}'
config_base[access_user_desc]='Участник экзамена #{0}'
config_base[access_pass_length]=8
config_base[access_pass_chars]='A-Za-z0-9'
config_base[take_snapshots]=true
config_base[run_vm_after_installation]=false

# ===== ШАБЛОНЫ С ОБРАЗАМИ =====
declare -A config_templates

config_templates[isp_template]="
    ostype       = l26
    cores        = 2
    memory       = 2048
    netifs_type  = virtio
    disk_type    = scsi
    scsihw       = virtio-scsi-single
    cpu          = host
    agent        = 1
    description  = ISP: Starterkit jeos-systemd
    boot_disk0   = _ISP_IMAGE_
"

config_templates[fw_hq_template]="
    ostype       = l26
    cores        = 4
    memory       = 4096
    netifs_type  = virtio
    disk_type    = scsi
    scsihw       = virtio-scsi-single
    cpu          = host
    agent        = 0
    description  = FW-HQ: Ideco NGFW Novum 21
    boot_disk0   = _FW_HQ_IMAGE_
"

config_templates[router_template]="
    ostype       = l26
    cores        = 2
    memory       = 1024
    netifs_type  = virtio
    disk_type    = scsi
    scsihw       = virtio-scsi-single
    cpu          = host
    agent        = 0
    description  = Маршрутизатор: EcoRouterOS
    boot_disk0   = _ROUTER_IMAGE_
"

config_templates[fw_br_template]="
    ostype       = l26
    cores        = 4
    memory       = 4096
    netifs_type  = virtio
    disk_type    = scsi
    scsihw       = virtio-scsi-single
    cpu          = host
    agent        = 0
    description  = FW-BR: ViPNet xFirewall
    boot_disk0   = _FW_BR_IMAGE_
"

config_templates[alt_server_template]="
    ostype       = l26
    cores        = 2
    memory       = 2048
    netifs_type  = virtio
    disk_type    = scsi
    scsihw       = virtio-scsi-single
    cpu          = host
    agent        = 1
    description  = Альт Сервер 11
    boot_disk0   = _ALT_SERVER_IMAGE_
"

config_templates[alt_workstation_template]="
    ostype       = l26
    cores        = 2
    memory       = 2048
    netifs_type  = virtio
    disk_type    = scsi
    scsihw       = virtio-scsi-single
    cpu          = host
    agent        = 1
    description  = Альт Рабочая станция 11
    boot_disk0   = _ALT_WORKSTATION_IMAGE_
"

config_templates[simply_template]="
    ostype       = l26
    cores        = 2
    memory       = 2048
    netifs_type  = virtio
    disk_type    = scsi
    scsihw       = virtio-scsi-single
    cpu          = host
    agent        = 1
    description  = Симпли Линукс 11
    boot_disk0   = _SIMPLY_IMAGE_
"

# Конфигурация стенда
_config_stand_1_var='Сетевая лаборатория'
declare -A config_stand_1_var

config_stand_1_var[_stand_config]="
    pool_name           = EXAM_{0}
    stands_display_desc = Сетевая лаборатория
    access_user_name    = Student{0}
"

config_stand_1_var[ISP]="
    config_template = isp_template
    description     = ISP: Стартовый набор jeos-systemd
    network_0       = {bridge=inet}
    network_1       = {bridge=ISP_to_HQ_{0}}
    network_2       = {bridge=ISP_to_BR_{0}}
    network_3       = {bridge=ISP_to_COD_{0}}
    network_4       = {bridge=ISP_to_OUT_{0}}
    startup         = order=1,up=10
"

config_stand_1_var[FW-HQ]="
    config_template = fw_hq_template
    description     = FW-HQ: Ideco NGFW Novum 21
    network_0       = {bridge=ISP_to_HQ_{0}}
    network_1       = {bridge=HQ_internal_{0}}
    startup         = order=2,up=20
"

config_stand_1_var[vSW-HQ]="
    config_template = alt_server_template
    description     = vSW-HQ: Альт Сервер 11 (в роли коммутатора)
    network_0       = {bridge=HQ_internal_{0}}
    network_1       = {bridge=HQ_servers_{0}}
    network_2       = {bridge=HQ_admins_{0}}
    network_3       = {bridge=HQ_clients_{0}}
    startup         = order=3,up=30
"

config_stand_1_var[srv-hq]="
    config_template = alt_server_template
    description     = SRV-HQ: Альт Сервер 11
    network_0       = {bridge=HQ_servers_{0}}
    disk1           = 50G
    startup         = order=4,up=40
"

config_stand_1_var[adm-hq]="
    config_template = alt_workstation_template
    description     = ADM-HQ: Альт Рабочая станция 11
    network_0       = {bridge=HQ_admins_{0}}
    startup         = order=4,up=40
"

config_stand_1_var[cli-hq]="
    config_template = alt_workstation_template
    description     = CLI-HQ: Альт Рабочая станция 11
    network_0       = {bridge=HQ_clients_{0}}
    startup         = order=4,up=40
"

config_stand_1_var[RTR-BR]="
    config_template = router_template
    description     = RTR-BR: EcoRouterOS
    network_0       = {bridge=ISP_to_BR_{0}}
    network_1       = {bridge=BR_to_FW_{0}}
    startup         = order=2,up=20
"

config_stand_1_var[FW-BR]="
    config_template = fw_br_template
    description     = FW-BR: ViPNet xFirewall
    network_0       = {bridge=BR_to_FW_{0}}
    network_1       = {bridge=BR_internal_{0}}
    startup         = order=3,up=30
"

config_stand_1_var[vSW-BR]="
    config_template = alt_server_template
    description     = vSW-BR: Альт Сервер 11 (в роли коммутатора)
    network_0       = {bridge=BR_internal_{0}}
    network_1       = {bridge=BR_servers_{0}}
    network_2       = {bridge=BR_clients_{0}}
    startup         = order=4,up=35
"

config_stand_1_var[srv-br]="
    config_template = alt_server_template
    description     = SRV-BR: Альт Сервер 11
    network_0       = {bridge=BR_servers_{0}}
    disk1           = 30G
    startup         = order=5,up=45
"

config_stand_1_var[cli-br]="
    config_template = alt_workstation_template
    description     = CLI-BR: Альт Рабочая станция 11
    network_0       = {bridge=BR_clients_{0}}
    startup         = order=5,up=45
"

config_stand_1_var[RTR-COD]="
    config_template = router_template
    description     = RTR-COD: EcoRouterOS
    network_0       = {bridge=ISP_to_COD_{0}}
    network_1       = {bridge=COD_internal_{0}}
    startup         = order=2,up=20
"

config_stand_1_var[SW-COD]="
    config_template = alt_server_template
    description     = SW-COD: Альт Сервер 11 (в роли коммутатора)
    network_0       = {bridge=COD_internal_{0}}
    network_1       = {bridge=COD_srv1_{0}}
    network_2       = {bridge=COD_srv2_{0}}
    network_3       = {bridge=COD_srv3_{0}}
    network_4       = {bridge=COD_ha1_{0}}
    network_5       = {bridge=COD_ha2_{0}}
    startup         = order=3,up=30
"

config_stand_1_var[SRV1-COD]="
    config_template = alt_server_template
    description     = SRV1-COD: Альт Сервер 11
    network_0       = {bridge=COD_srv1_{0}}
    disk1           = 40G
    startup         = order=4,up=40
"

config_stand_1_var[SRV2-COD]="
    config_template = alt_server_template
    description     = SRV2-COD: Альт Сервер 11
    network_0       = {bridge=COD_srv2_{0}}
    disk1           = 40G
    startup         = order=4,up=40
"

config_stand_1_var[SRV3-COD]="
    config_template = alt_server_template
    description     = SRV3-COD: Альт Сервер 11
    network_0       = {bridge=COD_srv3_{0}}
    disk1           = 40G
    startup         = order=4,up=40
"

config_stand_1_var[HA1-COD]="
    config_template = alt_server_template
    description     = HA1-COD: Альт Сервер 11 (узел кластера)
    network_0       = {bridge=COD_ha1_{0}}
    network_1       = {bridge=COD_ha_internal_{0}}
    disk1           = 10G
    startup         = order=4,up=40
"

config_stand_1_var[HA2-COD]="
    config_template = alt_server_template
    description     = HA2-COD: Альт Сервер 11 (узел кластера)
    network_0       = {bridge=COD_ha2_{0}}
    network_1       = {bridge=COD_ha_internal_{0}}
    disk1           = 10G
    startup         = order=4,up=40
"

config_stand_1_var[out-cli]="
    config_template = simply_template
    description     = OUT-CLI: Симпли Линукс 11
    network_0       = {bridge=ISP_to_OUT_{0}}
    startup         = order=2,up=20
"
EOF

# Подставляем ссылки в конфиг
sed -i "s|_ISP_IMAGE_|${ISO_ISP}|g" exam-config.conf
sed -i "s|_FW_HQ_IMAGE_|${ISO_FW_HQ}|g" exam-config.conf
sed -i "s|_ROUTER_IMAGE_|${ISO_ROUTER}|g" exam-config.conf
sed -i "s|_FW_BR_IMAGE_|${ISO_FW_BR}|g" exam-config.conf
sed -i "s|_ALT_SERVER_IMAGE_|${ISO_ALT_SERVER}|g" exam-config.conf
sed -i "s|_ALT_WORKSTATION_IMAGE_|${ISO_ALT_WORKSTATION}|g" exam-config.conf
sed -i "s|_SIMPLY_IMAGE_|${ISO_SIMPLY}|g" exam-config.conf

# Создаем скрипт запуска
cat > run.sh << 'EOF'
#!/bin/bash
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Запуск развертывания экзаменационных стендов${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "${YELLOW}Состав стенда:${NC}"
echo "  - ISP: Стартовый набор jeos-systemd"
echo "  - FW-HQ: Ideco NGFW Novum 21"
echo "  - SRV-HQ, SRV-BR, SW-COD, HA*, SRV*: Альт Сервер 11"
echo "  - ADM-HQ, CLI-HQ, CLI-BR: Альт Рабочая станция 11"
echo "  - RTR-BR, RTR-COD: EcoRouterOS"
echo "  - FW-BR: ViPNet xFirewall"
echo "  - OUT-CLI: Симпли Линукс 11"
echo -e "${GREEN}========================================${NC}"

# Запрос количества стендов
read -p "Введите количество стендов (например 1-5 или 1,3,5): " STAND_NUMS

if [ -z "$STAND_NUMS" ]; then
    STAND_NUMS="1"
    echo -e "Используется значение по умолчанию: 1"
fi

# Подсчет количества ВМ в одном стенде
VM_COUNT=19
TOTAL_VM=$(( $(echo $STAND_NUMS | tr '-' ' ' | awk '{if($2) print $2-$1+1; else print 1}') * $VM_COUNT ))
echo -e "${YELLOW}Будет создано ВМ: $TOTAL_VM${NC}"

echo -e "\nВыберите режим:"
echo "1. Интерактивный режим (можно изменить настройки)"
echo "2. Автоматический режим (без вопросов)"
echo "3. Тестовый режим (проверка без создания)"
read -p "Ваш выбор [1/2/3]: " MODE

case $MODE in
    2)
        echo -e "${GREEN}Запуск в автоматическом режиме...${NC}"
        ./PVE-ASDaC-BASH.sh -c exam-config.conf -n $STAND_NUMS --silent-install
        ;;
    3)
        echo -e "${GREEN}Запуск в тестовом режиме...${NC}"
        ./PVE-ASDaC-BASH.sh -c exam-config.conf -n $STAND_NUMS --dry-run
        ;;
    *)
        echo -e "${GREEN}Запуск в интерактивном режиме...${NC}"
        ./PVE-ASDaC-BASH.sh -c exam-config.conf -n $STAND_NUMS
        ;;
esac

if [ $? -eq 0 ]; then
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}✅ Развертывание успешно завершено!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo -e "${YELLOW}📋 Учетные данные будут выведены выше${NC}"
else
    echo -e "${RED}========================================${NC}"
    echo -e "${RED}❌ Ошибка при развертывании!${NC}"
    echo -e "${RED}========================================${NC}"
fi
EOF

chmod +x run.sh

echo "✅ Готово! Все файлы созданы."
echo "📝 Созданы шаблоны для каждого типа ОС:"
echo "   1. isp_template - jeos-systemd"
echo "   2. fw_hq_template - Ideco NGFW"
echo "   3. router_template - EcoRouterOS"
echo "   4. fw_br_template - ViPNet xFirewall"
echo "   5. alt_server_template - Альт Сервер 11"
echo "   6. alt_workstation_template - Альт Рабочая станция 11"
echo "   7. simply_template - Симпли Линукс 11"
echo "➡️  Запустите: ./run.sh"
