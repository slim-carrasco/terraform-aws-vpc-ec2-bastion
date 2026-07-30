variable "vpc_cidr" {
  description = "CIDR block de la VPC principal. Cambiar si hay overlap con otra red existente."
  type        = string
  default     = "172.16.0.0/16"
}

variable "subnet_pub_cidr" {
  description = "CIDR block de la subnet pública. Debe ser subconjunto del vpc_cidr."
  type        = string
  default     = "172.16.0.0/19"
}

variable "subnet_pub_az" {
  description = "Availability Zone para la subnet pública."
  type        = string
  default     = "us-east-1a"
}

variable "ambiente" {
  description = "Ambiente de despliegue. Valores válidos: dev, prod. Afecta el tipo de instancia EC2."
  type        = string
  default     = "dev"
}

variable "sns_email" {
  description = "Email que recibe alertas de CloudWatch cuando la CPU supera el umbral."
  type        = string
  default     = "tu@email.com"
}

variable "cpu_threshold" {
  description = "Porcentaje de CPU que dispara la alarma de CloudWatch. Rango recomendado: 60-80."
  type        = number
  default     = 25
}
