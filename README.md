# Ubuntu Server Configuration

Scripts de configuración automatizada para un servidor Ubuntu Server. Incluye hardening de seguridad, gestión de usuarios, reglas de firewall e instalación de servicios esenciales.

Este repositorio está pensado para quienes necesitan preparar un servidor Ubuntu de forma rápida y repetible, ya sea en un entorno de pruebas (máquina virtual) o en un servidor físico/productivo.

> **Nota**
> Antes de ejecutar estos scripts en un servidor real, se recomienda probarlos primero en una máquina virtual. Esta guía documenta paso a paso cómo preparar dicho entorno de pruebas usando VirtualBox.

---

## Tabla de contenido

- [Ubuntu Server Configuration](#ubuntu-server-configuration)
  - [Tabla de contenido](#tabla-de-contenido)
  - [Requisitos previos](#requisitos-previos)
  - [Instalación](#instalación)
  - [Configuración de la máquina virtual (VirtualBox)](#configuración-de-la-máquina-virtual-virtualbox)
    - [1. Creación de la máquina virtual](#1-creación-de-la-máquina-virtual)
    - [2. Configuración del usuario](#2-configuración-del-usuario)
    - [3. Hardware virtual (memoria y CPU)](#3-hardware-virtual-memoria-y-cpu)
    - [4. Disco duro virtual](#4-disco-duro-virtual)
    - [5. Ajustes adicionales de la VM](#5-ajustes-adicionales-de-la-vm)
      - [Pantalla](#pantalla)
      - [Sistema — Procesador](#sistema--procesador)
      - [Red](#red)
    - [6. Primer encendido del servidor](#6-primer-encendido-del-servidor)
  - [Configuración de SSH](#configuración-de-ssh)
    - [1. Verificar la IP del servidor](#1-verificar-la-ip-del-servidor)
    - [2. Instalar el servidor SSH](#2-instalar-el-servidor-ssh)
    - [3. Verificar el estado del servicio](#3-verificar-el-estado-del-servicio)
    - [4. Verificar el puerto de escucha](#4-verificar-el-puerto-de-escucha)
    - [5. Conectarte desde una terminal externa](#5-conectarte-desde-una-terminal-externa)
  - [Ejecución del script](#ejecución-del-script)
  - [Estado del proyecto](#estado-del-proyecto)

---

## Requisitos previos

Antes de comenzar, asegúrate de contar con lo siguiente:

- VirtualBox instalado en tu equipo (o un servidor físico con Ubuntu Server ya instalado).
- La imagen ISO de Ubuntu Server, disponible en [ubuntu.com/download/server](https://ubuntu.com/download/server).
- Acceso a una terminal (Linux/macOS) o PowerShell (Windows) para conectarte al servidor de forma remota.
- Conocimientos básicos de línea de comandos en Linux.

---

## Instalación

1. Descarga la imagen ISO de Ubuntu Server desde el sitio oficial.
2. Crea la máquina virtual siguiendo la sección [Configuración de la máquina virtual](#configuración-de-la-máquina-virtual-virtualbox).
3. Una vez que el servidor esté encendido y accesible por SSH, clona este repositorio y ejecuta el script de configuración (ver [Ejecución del script](#ejecución-del-script)).

---

## Configuración de la máquina virtual (VirtualBox)

### 1. Creación de la máquina virtual

Dentro de VirtualBox, ingresa a la opción **Nueva**.

![alt text](./img/image3.png)

Al ingresar, aparecerá una ventana similar a la siguiente:

![alt text](./img/image1.png)

En esta ventana debes configurar:

| Campo | Valor recomendado |
|---|---|
| **VM name** | Nombre de tu máquina virtual |
| **ISO Image** | Selecciona la ISO de Ubuntu Server ya descargada |

> **Nota**
> La ISO puede descargarse desde [https://ubuntu.com/download/server](https://ubuntu.com/download/server).

Selecciona la casilla **Proceed with unattended installation**.

### 2. Configuración del usuario

En la misma ventana, dentro del campo **Username**, se recomienda agregar un usuario:

![alt text](./img/image2.png)

### 3. Hardware virtual (memoria y CPU)

En la sección **Specify Virtual Hardware**:

- **Base memory:** lo más recomendable es no sobrepasar la línea roja indicada por VirtualBox. Este valor puede calcularse según tus necesidades y el propósito de la VM.
- **Number of CPUs:** se recomienda usar 6, o bien no sobrepasar la línea roja.

![alt text](./img/image4.png)

### 4. Disco duro virtual

En **Virtual Hard Disk**, lo más recomendable es dejar el valor predeterminado, aunque esto dependerá de la capacidad de almacenamiento que quieras otorgarle a la máquina.

![alt text](./img/image5.png)

Al finalizar esta sección, haz clic en **Siguiente**.

### 5. Ajustes adicionales de la VM

Con la máquina virtual creada, haz clic derecho sobre ella en el panel izquierdo para desplegar el menú de opciones:

![alt text](./img/image6.png)

Selecciona **Configuración**.

#### Pantalla

Dirígete a la sección **Pantalla** y configura:

- **Graphics Controller:** `VBoxSVGA`
- **3D Acceleration:** si la casilla se selecciona automáticamente, déjala activada.

![alt text](./img/image7.png)

#### Sistema — Procesador

En el panel izquierdo, dirígete a **Sistema > Procesador**. En la barra de **Processing Cap**, se recomienda reducirla al 25%.

![alt text](./img/image8.png)

#### Red

En el panel izquierdo, dirígete a **Red**, dentro del **Adaptador 1**, en la pestaña **Conectado a**, selecciona **Adaptador puente**.

> **Importante**
> Esta opción es necesaria para poder comunicarnos con el servidor desde una terminal externa (Ubuntu, WSL o PowerShell) en otra máquina de la misma red.

![alt text](./img/image9.png)

Al finalizar, haz clic en **Aceptar** y enciende la máquina virtual.

### 6. Primer encendido del servidor

Si se siguieron correctamente los pasos anteriores, el servidor debería iniciar de la siguiente manera:

![alt text](./img/image10.png)

Ingresa el usuario y la contraseña configurados en el paso [2](#2-configuración-del-usuario).

---

## Configuración de SSH

Para poder conectarte al servidor desde una terminal externa o PowerShell, es necesario configurar el servicio SSH.

### 1. Verificar la IP del servidor

Utiliza cualquiera de los siguientes comandos (la IP a usar es la que inicia con `192.` seguida de más números):

```bash
ip a
```

```bash
ip addr show
```

```bash
hostname -I
```

### 2. Instalar el servidor SSH

En el servidor (consola física), ejecuta:

```bash
sudo apt-get update
sudo apt-get install openssh-server -y
```

### 3. Verificar el estado del servicio

```bash
sudo systemctl status ssh
```

Si el servicio no está activo, actívalo e inícialo:

```bash
sudo systemctl enable ssh
sudo systemctl start ssh
```

### 4. Verificar el puerto de escucha

Por defecto, SSH escucha en el puerto 22:

```bash
sudo ss -tlnp | grep ssh
```

Deberías obtener una salida similar a: LISTEN 0 128 0.0.0.0:22



### 5. Conectarte desde una terminal externa

Desde tu terminal **local** (no en el servidor), ya sea Linux o PowerShell, ejecuta:

```bash
ssh <usuario_del_principio>@192.<tu_ip>
```

Cuando se te solicite, escribe `yes` para aceptar la huella del host.

Si todo fue configurado correctamente, deberías ver la sesión del servidor corriendo desde tu terminal externa.

> ✅ **Listo.** En este punto ya tienes el servidor accesible por SSH desde otra máquina.

---

## Ejecución del script

> **Importante**
> Para ejecutar el script es obligatorio estar conectado directamente en el servidor (por consola o vía SSH).

1. Clona el repositorio:

```bash
   git clone https://github.com/ManuelVzEs/Ubuntu-server-configuration.git
```

2. Ingresa a la carpeta del proyecto:

```bash
   cd Ubuntu-server-configuration
```

3. Otorga permisos de ejecución al script:

```bash
   chmod +x setup.sh
```

4. Ejecuta el script:

```bash
   sudo ./setup.sh
```

Al finalizar, tu servidor tendrá una configuración base lista para usarse, lo cual te ahorra tiempo en tareas iniciales de preparación.

---

## Estado del proyecto

Esta es una configuración básica que cubre lo esencial para dejar un servidor Ubuntu operativo y accesible. El proyecto continúa en desarrollo activo y se irán incorporando mejoras adicionales a largo plazo. 📌