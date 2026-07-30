#Terraform VPC con EC2, Cloudwatch, SNS, IAM
Proyecto usando los servicios comunes de AWS, EC2, SNS, CloudWatch, IAM role, haciendo uso de una subnet publica, usando terraform como IaC para una instancia como bastion.

##Servicios de AWS
|Servicios	|Propósito|
|-|-|
|VPC|	Crear un red en la nube, aislando y segmentando recurso con control total de IP, subnets y routing|
|EC2|	Ejecutar servidores virtuales|
|CloudWatch |Monitoreo|
|SNS| Mensajeria|
|IAM |Asignacion de roles|

##Tecnologias
|Tecnologias	|Versión	|Propósito|
|-|-|-|
|Terraform	|1.15.6	|Gestionar IaC(Infraestructura como Codigo)|
##Lenguajes / Estándares
|Lenguaje	|Propósito|
|HCL        |     Lenguaje declarativo de Hashicorp para describir infraestructura| 
##Requisitos
- Usuario IAM con permisos sobre VPC, EC2, CloudWatch, SNS e IAM
- AWS CLI configurada
- Terraform CLI configurada



Instalación y uso
1.- Hacer git clone
```bash
git clone https://github.com/slim-carrasco/terraform-aws-vpc-ec2-bastion.git
```
2.- Ir a la carpeta
3.- Configurar terraform.tfvars con datos reales(email e IPs)
4.- Hacemos terraform init previamente echa la configuracion de esta para CLI
```bash
terraform init
```
5.- Hacemos terraform plan(leemos para confirmar)
```bash
terraform plan
```
6.- Hacemos terraform apply para que se aplique los cambios que se hara previamente visto en el plan
```bash
terraform apply
```
7.- Verificar en el panel de AWS o conectando a la instancia
```bash
systemctl status amazon-cloudwatch-agent
```

##Destrucción de recursos
Una vez echo todos los pasos anteriores se pueden destruir con el coamndo terraform destroy en la carpeta previametne corrido los pasos
```bash
terraform destroy
```

##Arquitectura
Internet->IGW->VPC->Subnet->EC2
El usuario esta en internet y entra a la infraestructura mediante IGW que redirige todo el trafico a la VPC
La VPC posee una subred una publica(subnet-publica)
Se tiene dos RT, la Main Route Table que es la por defecto AWS lo gestiona, otra que es la rtb-publica la que creamos nosotros a la que esta asociada la subnet-publica y el acceso a internet mediante IGW

Usuario
    │
Internet
    │
  IGW (igw-proyecto)
    │
  VPC (172.16.0.0/16)
    ├── subnet-publica (172.16.0.0/19)
            │
           EC2 (bastion) <- SSH desde IP autorizada
    
   

##Estructura de archivos
terraform-aws-vpc-ec2-bastion/
├── compute.tf
├── monitoring.tf
├── provider.tf
├── networking.tf
├── iam.tf
├── variables.tf
├── terraform.tfvars.example
└── README.md

##Problemas comunes
IP dinámica que cambia, pierdes acceso SSH -> Solución correcta: VPN o Bastion Host, el puerto 22 no debe estar expuesto directo a internet

##Próximas mejoras
-[ ]IP publica sin dominio ni load balancer en la EC2
 
##Características técnicas
- IAM Role con permisos minimos para CloudWatch ademas de recolectar autenticaciones en /var/log/auth.log
- Creacion automatica de toda la infraestructura con terraform
- Servicio de mensajeria con SNS

##Nota de seguridad
SSH esta restringido por IP y no por acceso publico por seguridad, en caso de ser publico cualquiera podria intentar conectarse lo cual vulneraria la instancia
