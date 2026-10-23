#!/bin/bash
# ==================================================
#  Configuracion Automatizada de Servidor Ubuntu
#    Version: 1.0
#    Modo: Interactivo
# ==================================================

set -e  # Detener el script si hay algun error

# =============================================
# CONFIGURACION DE COLORES PARA OUTPUT
# =============================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# =============================================
# FUNCIONES DE UTILIDAD
# =============================================

# Funcion para mostrar mensajes con formato
print_header() {
    echo -e "\n${BOLD}${BLUE}=======================================================${NC}"
    echo -e "${BOLD}${CYAN}  $1${NC}"
    echo -e "${BOLD}${BLUE}=======================================================${NC}\n"
}

print_success() {
    echo -e "${GREEN} $1${NC}"
}

print_error() {
    echo -e "${RED} $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}  $1${NC}"
}

print_info() {
    echo -e "${CYAN}i  $1${NC}"
}

print_step() {
    echo -e "${MAGENTA} $1${NC}"
}

# Funcion para validar que no este vacio
validate_not_empty() {
    if [ -z "$1" ]; then
        return 1
    else
        return 0
    fi
}

# Funcion para validar email
validate_email() {
    if [[ "$1" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
        return 0
    else
        return 1
    fi
}

# Funcion para validar contrasena (minimo 8 caracteres)
validate_password() {
    if [ ${#1} -lt 8 ]; then
        return 1
    else
        return 0
    fi
}

# Funcion para validar puerto SSH (entre 1 y 65535)
validate_port() {
    if [[ "$1" =~ ^[0-9]+$ ]] && [ "$1" -ge 1 ] && [ "$1" -le 65535 ]; then
        return 0
    else
        return 1
    fi
}

# =============================================
# INICIO DEL SCRIPT
# =============================================

clear

# Banner de bienvenida
echo -e "${BOLD}${GREEN}"
echo "  UBUNTU SERVER CONFIGURATION"
echo -e "${NC}"
echo -e "${BOLD}${CYAN}  Configuracion Automatizada de Servidor Ubuntu${NC}"
echo -e "${BOLD}${YELLOW}  ================================================${NC}\n"

print_info "Este script te guiara paso a paso para configurar tu servidor Ubuntu."
print_warning "Necesitaras permisos de sudo para ejecutar este script."
echo ""

# Verificar que se esta ejecutando en Ubuntu
if ! grep -q "Ubuntu" /etc/os-release; then
    print_error "Este script esta disenado para Ubuntu. No se ejecutara en otros sistemas."
    exit 1
fi

print_success "Sistema Ubuntu detectado correctamente."
echo ""

# =============================================
# PASO 1: CONFIGURACION DE USUARIO
# =============================================
print_header " CONFIGURACION DE USUARIO"

# Solicitar nombre de usuario
while true; do
    echo -e "${BOLD}${CYAN}Que nombre de usuario deseas crear?${NC}"
    read -p "  Nombre de usuario: " USERNAME
    
    if validate_not_empty "$USERNAME"; then
        # Verificar si el usuario ya existe
        if id "$USERNAME" &>/dev/null; then
            print_warning "El usuario '$USERNAME' ya existe en el sistema."
            read -p "  Deseas usar este usuario existente? (s/n): " USE_EXISTING
            if [[ "$USE_EXISTING" =~ ^[Ss]$ ]]; then
                print_success "Usando usuario existente: $USERNAME"
                USER_EXISTS=true
                break
            else
                print_info "Por favor, elige otro nombre de usuario."
                continue
            fi
        else
            print_success "Nombre de usuario valido: $USERNAME"
            USER_EXISTS=false
            break
        fi
    else
        print_error "El nombre de usuario no puede estar vacio."
    fi
done
echo ""

# Solicitar contrasena (solo si el usuario no existe)
if [ "$USER_EXISTS" = false ]; then
    while true; do
        echo -e "${BOLD}${CYAN}Ingresa la contrasena para el usuario '$USERNAME'${NC}"
        read -sp "  Contrasena (minimo 8 caracteres): " PASSWORD
        echo ""
        read -sp "  Confirmar contrasena: " PASSWORD_CONFIRM
        echo ""
        
        if ! validate_password "$PASSWORD"; then
            print_error "La contrasena debe tener al menos 8 caracteres."
        elif [ "$PASSWORD" != "$PASSWORD_CONFIRM" ]; then
            print_error "Las contrasenas no coinciden."
        else
            print_success "Contrasena valida."
            break
        fi
    done
    echo ""
fi

# Solicitar email
while true; do
    echo -e "${BOLD}${CYAN}Ingresa tu email (para notificaciones del sistema)${NC}"
    read -p "  Email: " EMAIL
    
    if validate_email "$EMAIL"; then
        print_success "Email valido: $EMAIL"
        break
    else
        print_error "Email invalido. Por favor, ingresa un email con formato valido."
    fi
done
echo ""

# =============================================
# PASO 2: CONFIGURACION DE SSH
# =============================================
print_header " CONFIGURACION DE SSH"

# Solicitar puerto SSH
while true; do
    echo -e "${BOLD}${CYAN}Que puerto deseas usar para SSH?${NC}"
    echo "  (Recomendado: 22, 2222, o un numero > 1024)"
    read -p "  Puerto SSH: " SSH_PORT
    
    if validate_port "$SSH_PORT"; then
        print_success "Puerto valido: $SSH_PORT"
        break
    else
        print_error "Puerto invalido. Debe ser un numero entre 1 y 65535."
    fi
done
echo ""

# Preguntar si desea deshabilitar login por contrasena
echo -e "${BOLD}${CYAN}Deseas deshabilitar el login por contrasena y usar solo llaves SSH?${NC}"
echo "  (Recomendado para seguridad, pero necesitas tener tu llave publica)"
read -p "  Deshabilitar login por contrasena? (s/n): " DISABLE_PASSWORD_AUTH
if [[ "$DISABLE_PASSWORD_AUTH" =~ ^[Ss]$ ]]; then
    DISABLE_PASSWORD_AUTH=true
    print_info "Login por contrasena sera deshabilitado."
    
    # Preguntar por la llave publica
    echo -e "${BOLD}${CYAN}Deseas agregar una llave SSH publica ahora?${NC}"
    read -p "  Agregar llave publica? (s/n): " ADD_SSH_KEY
    if [[ "$ADD_SSH_KEY" =~ ^[Ss]$ ]]; then
        read -p "  Pega tu llave publica (comienza con ssh-rsa o similar): " SSH_PUBLIC_KEY
    fi
else
    DISABLE_PASSWORD_AUTH=false
    print_info "Login por contrasena permanecera habilitado."
fi
echo ""

# =============================================
# PASO 3: CONFIGURACION DE FIREWALL
# =============================================
print_header "  CONFIGURACION DE FIREWALL (UFW)"

echo -e "${BOLD}${CYAN}Que puertos deseas abrir en el firewall?${NC}"
echo "  Puertos comunes:"
echo "    - 80 (HTTP)"
echo "    - 443 (HTTPS)"
echo "    - $SSH_PORT (SSH)"
echo ""

# Inicializar array de puertos
PORTS_TO_OPEN=("$SSH_PORT")

# Preguntar por puertos adicionales
while true; do
    read -p "  Agregar otro puerto? (ej: 80, 443, 3306) o 'n' para continuar: " EXTRA_PORT
    
    if [[ "$EXTRA_PORT" =~ ^[Nn]$ ]]; then
        break
    elif validate_port "$EXTRA_PORT"; then
        PORTS_TO_OPEN+=("$EXTRA_PORT")
        print_success "Puerto $EXTRA_PORT agregado."
    else
        print_error "Puerto invalido. Debe ser un numero entre 1 y 65535."
    fi
done

# Mostrar resumen de puertos
echo ""
print_info "Puertos que se abriran: ${PORTS_TO_OPEN[*]}"
echo ""

# =============================================
# PASO 4: PAQUETES Y SERVICIOS
# =============================================
print_header " PAQUETES Y SERVICIOS"

echo -e "${BOLD}${CYAN}Selecciona los paquetes que deseas instalar:${NC}"
echo ""

declare -A PACKAGES
PACKAGES["nginx"]="Nginx (Servidor Web)"
PACKAGES["apache2"]="Apache (Servidor Web)"
PACKAGES["mysql-server"]="MySQL (Base de Datos)"
PACKAGES["postgresql"]="PostgreSQL (Base de Datos)"
PACKAGES["docker.io"]="Docker (Contenedores)"
PACKAGES["nodejs"]="Node.js (JavaScript Runtime)"
PACKAGES["python3-pip"]="Python3 PIP (Gestor de paquetes Python)"
PACKAGES["fail2ban"]="Fail2ban (Proteccion contra ataques)"
PACKAGES["certbot"]="Certbot (SSL/TLS Let's Encrypt)"

# Mostrar paquetes y preguntar
SELECTED_PACKAGES=()
for pkg in "${!PACKAGES[@]}"; do
    read -p "  Instalar ${PACKAGES[$pkg]}? (s/n): " INSTALL_$pkg
    if [[ "$(eval echo \$INSTALL_$pkg)" =~ ^[Ss]$ ]]; then
        SELECTED_PACKAGES+=("$pkg")
        print_success "Se instalara: ${PACKAGES[$pkg]}"
    fi
done
echo ""

# =============================================
# PASO 5: CONFIGURACION DE SWAP
# =============================================
print_header " CONFIGURACION DE MEMORIA SWAP"

echo -e "${BOLD}${CYAN}Deseas configurar memoria swap?${NC}"
echo "  (Recomendado: 2GB para servidores con menos de 4GB RAM)"
read -p "  Configurar swap? (s/n): " CONFIGURE_SWAP

if [[ "$CONFIGURE_SWAP" =~ ^[Ss]$ ]]; then
    while true; do
        read -p "  Tamano de swap en GB (ej: 2, 4, 8): " SWAP_SIZE
        if [[ "$SWAP_SIZE" =~ ^[0-9]+$ ]] && [ "$SWAP_SIZE" -gt 0 ]; then
            print_success "Se configurara $SWAP_SIZE GB de swap"
            break
        else
            print_error "Debes ingresar un numero entero positivo."
        fi
    done
fi
echo ""

# =============================================
# RESUMEN DE CONFIGURACION
# =============================================
print_header " RESUMEN DE CONFIGURACION"

echo -e "${BOLD}${GREEN}Revisa la configuracion antes de continuar:${NC}"
echo ""
echo -e "  ${CYAN} Usuario:${NC} $USERNAME"
if [ "$USER_EXISTS" = false ]; then
    echo -e "  ${CYAN} Contrasena:${NC} ********"
fi
echo -e "  ${CYAN} Email:${NC} $EMAIL"
echo -e "  ${CYAN} Puerto SSH:${NC} $SSH_PORT"
echo -e "  ${CYAN} Login por contrasena SSH:${NC} $([ "$DISABLE_PASSWORD_AUTH" = true ] && echo "Deshabilitado" || echo "Habilitado")"
echo -e "  ${CYAN}  Puertos abiertos:${NC} ${PORTS_TO_OPEN[*]}"
echo -e "  ${CYAN} Paquetes a instalar:${NC} ${SELECTED_PACKAGES[*]:-Ninguno}"
[ -n "$SWAP_SIZE" ] && echo -e "  ${CYAN} Swap:${NC} $SWAP_SIZE GB"
echo ""

read -p "  Continuar con la configuracion? (s/n): " CONFIRM
if ! [[ "$CONFIRM" =~ ^[Ss]$ ]]; then
    print_info "Configuracion cancelada."
    exit 0
fi

# =============================================
# EJECUCION DE LA CONFIGURACION
# =============================================
print_header " APLICANDO CONFIGURACION"

# --- 1. Actualizar sistema ---
print_step "Actualizando repositorios y paquetes..."
sudo apt update && sudo apt upgrade -y
print_success "Sistema actualizado"

# --- 2. Crear usuario (si no existe) ---
if [ "$USER_EXISTS" = false ]; then
    print_step "Creando usuario $USERNAME..."
    sudo useradd -m -s /bin/bash $USERNAME
    echo "$USERNAME:$PASSWORD" | sudo chpasswd
    sudo usermod -aG sudo $USERNAME
    print_success "Usuario $USERNAME creado"
fi

# --- 3. Crear directorio .ssh para el usuario ---
print_step "Configurando directorio SSH..."
sudo mkdir -p /home/$USERNAME/.ssh
sudo chmod 700 /home/$USERNAME/.ssh
sudo chown $USERNAME:$USERNAME /home/$USERNAME/.ssh

# Agregar llave publica si se proporciono
if [ -n "$SSH_PUBLIC_KEY" ]; then
    echo "$SSH_PUBLIC_KEY" | sudo tee /home/$USERNAME/.ssh/authorized_keys > /dev/null
    sudo chmod 600 /home/$USERNAME/.ssh/authorized_keys
    sudo chown $USERNAME:$USERNAME /home/$USERNAME/.ssh/authorized_keys
    print_success "Llave SSH publica agregada"
fi

# --- 4. Configurar SSH ---
print_step "Configurando SSH..."
SSHD_CONFIG="/etc/ssh/sshd_config"

# Cambiar puerto
sudo sed -i "s/^#Port 22/Port $SSH_PORT/" $SSHD_CONFIG
if ! grep -q "^Port $SSH_PORT" $SSHD_CONFIG; then
    echo "Port $SSH_PORT" | sudo tee -a $SSHD_CONFIG
fi

# Deshabilitar login por contrasena si se solicito
if [ "$DISABLE_PASSWORD_AUTH" = true ]; then
    sudo sed -i "s/^#PasswordAuthentication yes/PasswordAuthentication no/" $SSHD_CONFIG
    echo "PasswordAuthentication no" | sudo tee -a $SSHD_CONFIG
fi

# Deshabilitar login de root
sudo sed -i "s/^#PermitRootLogin prohibit-password/PermitRootLogin no/" $SSHD_CONFIG
echo "PermitRootLogin no" | sudo tee -a $SSHD_CONFIG

# Reiniciar SSH
sudo systemctl restart sshd
print_success "SSH configurado"

# --- 5. Configurar firewall ---
print_step "Configurando firewall..."
sudo apt install ufw -y

# Configurar reglas
for port in "${PORTS_TO_OPEN[@]}"; do
    sudo ufw allow $port/tcp
    print_info "Puerto $port/tcp abierto"
done

# Habilitar firewall (esperando confirmacion automatica)
echo "y" | sudo ufw enable
print_success "Firewall configurado y habilitado"

# --- 6. Instalar paquetes ---
if [ ${#SELECTED_PACKAGES[@]} -gt 0 ]; then
    print_step "Instalando paquetes seleccionados..."
    for pkg in "${SELECTED_PACKAGES[@]}"; do
        print_info "Instalando $pkg..."
        sudo apt install -y $pkg
    done
    print_success "Paquetes instalados"
fi

# --- 7. Configurar swap ---
if [ -n "$SWAP_SIZE" ]; then
    print_step "Configurando swap de $SWAP_SIZE GB..."
    sudo fallocate -l ${SWAP_SIZE}G /swapfile
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
    print_success "Swap configurado"
fi

# --- 8. Guardar email ---
echo "$EMAIL" | sudo tee /home/$USERNAME/.email > /dev/null
sudo chown $USERNAME:$USERNAME /home/$USERNAME/.email
print_success "Email guardado"

# --- 9. Crear archivo de informacion ---
print_step "Creando archivo de informacion del servidor..."
cat << EOF | sudo tee /home/$USERNAME/server_info.txt > /dev/null
============================================
  INFORMACION DEL SERVIDOR
============================================
  Usuario: $USERNAME
  Email: $EMAIL
  Puerto SSH: $SSH_PORT
  Fecha de configuracion: $(date)
============================================

Puertos abiertos: ${PORTS_TO_OPEN[*]}
Paquetes instalados: ${SELECTED_PACKAGES[*]:-Ninguno}
Swap: ${SWAP_SIZE:-No configurado} GB
EOF
sudo chown $USERNAME:$USERNAME /home/$USERNAME/server_info.txt
print_success "Informacion guardada en /home/$USERNAME/server_info.txt"

# =============================================
# FINALIZACION
# =============================================
print_header " CONFIGURACION COMPLETADA"

echo -e "${GREEN}El servidor ha sido configurado exitosamente!${NC}"
echo ""
echo -e "${BOLD}${YELLOW} INFORMACION IMPORTANTE:${NC}"
echo -e "   Usuario: ${GREEN}$USERNAME${NC}"
echo -e "   Puerto SSH: ${GREEN}$SSH_PORT${NC}"
if [ "$DISABLE_PASSWORD_AUTH" = true ]; then
    echo -e "   Login por contrasena: ${RED}Deshabilitado${NC}"
    echo -e "    Asegurate de tener tu llave SSH configurada"
else
    echo -e "   Login por contrasena: ${YELLOW}Habilitado${NC}"
fi
echo -e "   Email configurado: ${GREEN}$EMAIL${NC}"
echo ""

echo -e "${BOLD}${CYAN} COMANDOS UTILES:${NC}"
echo "  Conectar al servidor desde otro equipo:"
echo "    ssh -p $SSH_PORT $USERNAME@IP_DEL_SERVIDOR"
echo ""
echo "  Ver informacion del servidor:"
echo "    cat /home/$USERNAME/server_info.txt"
echo ""

echo -e "${BOLD}${YELLOW}  RECOMENDACIONES DE SEGURIDAD:${NC}"
echo "  1. Cambia tu contrasena regularmente: passwd"
echo "  2. Manten el sistema actualizado: sudo apt update && sudo apt upgrade"
echo "  3. Revisa los logs del sistema: sudo journalctl -xe"
echo "  4. Si deshabilitaste login por contrasena, guarda tu llave privada en un lugar seguro"
echo ""

echo -e "${BOLD}${GREEN}Tu servidor esta listo para usar! ${NC}"

# =============================================
# FIN DEL SCRIPT
# =============================================