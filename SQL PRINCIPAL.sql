DROP DATABASE IF EXISTS centro_salud;
CREATE DATABASE centro_salud;
USE centro_salud;

-- 1. Personas.
CREATE TABLE personas (
id_persona INT AUTO_INCREMENT PRIMARY KEY,
dni VARCHAR(20) NOT NULL UNIQUE,
nombre VARCHAR(80) NOT NULL,
apellidos VARCHAR(120) NOT NULL,
telefono VARCHAR(25),
email VARCHAR(120),
direccion VARCHAR(200),
fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--  Especialidades medicas.
CREATE TABLE especialidades (
id_especialidad INT AUTO_INCREMENT PRIMARY KEY,
nombre VARCHAR(100) NOT NULL UNIQUE,
descripcion VARCHAR(200)
);

-- Medicos
CREATE TABLE medicos (
id_medico INT AUTO_INCREMENT PRIMARY KEY,
id_persona INT NOT NULL UNIQUE,
id_especialidad INT NOT NULL,
num_colegiado VARCHAR(30) NOT NULL UNIQUE,
tipo_medico ENUM('TITULAR', 'INTERINO', 'SUSTITUTO') NOT NULL,
activo BOOLEAN NOT NULL DEFAULT TRUE,
CONSTRAINT fk_medicos_persona FOREIGN KEY (id_persona) REFERENCES personas(id_persona),
CONSTRAINT fk_medicos_especialidad FOREIGN KEY (id_especialidad) REFERENCES especialidades(id_especialidad)
);

-- Horarios semanales de consulta por medico
CREATE TABLE horarios_consulta (
id_horario INT AUTO_INCREMENT PRIMARY KEY,
id_medico INT NOT NULL,
dia_semana ENUM('LUNES', 'MARTES', 'MIERCOLES', 'JUEVES', 'VIERNES', 'SABADO', 'DOMINGO') NOT NULL,
hora_inicio TIME NOT NULL,
hora_fin TIME NOT NULL,
CONSTRAINT fk_horarios_medico FOREIGN KEY (id_medico) REFERENCES medicos(id_medico),
CONSTRAINT chk_horas_validas CHECK (hora_fin > hora_inicio)
);

-- 5. Sustituciones medicas
CREATE TABLE sustituciones (
id_sustitucion INT AUTO_INCREMENT PRIMARY KEY,
id_medico_sustituto INT NOT NULL,
id_medico_sustituido INT NOT NULL,
fecha_inicio DATE NOT NULL,
fecha_fin DATE NOT NULL,
motivo VARCHAR(200),
CONSTRAINT fk_sust_sustituto FOREIGN KEY (id_medico_sustituto) REFERENCES medicos(id_medico),
CONSTRAINT fk_sust_sustituido FOREIGN KEY (id_medico_sustituido) REFERENCES medicos(id_medico),
CONSTRAINT chk_fechas_sust CHECK (fecha_fin >= fecha_inicio),
CONSTRAINT chk_medicos_distintos CHECK (id_medico_sustituto <> id_medico_sustituido)
);

-- 6. Tipos de empleado no medico
CREATE TABLE tipos_empleado (
id_tipo_empleado INT AUTO_INCREMENT PRIMARY KEY,
codigo ENUM('ATS', 'AUX_ENFERMERIA', 'CELADOR', 'ADMINISTRATIVO') NOT NULL UNIQUE,
nombre VARCHAR(100) NOT NULL
);

-- 7. Empleados no medicos
CREATE TABLE empleados (
id_empleado INT AUTO_INCREMENT PRIMARY KEY,
id_persona INT NOT NULL UNIQUE,
id_tipo_empleado INT NOT NULL,
fecha_contratacion DATE NOT NULL,
activo BOOLEAN NOT NULL DEFAULT TRUE,
CONSTRAINT fk_empleados_persona FOREIGN KEY (id_persona) REFERENCES personas(id_persona),
CONSTRAINT fk_empleados_tipo FOREIGN KEY (id_tipo_empleado) REFERENCES tipos_empleado(id_tipo_empleado)
);

-- 8. Supervision de medicos por empleados (coordinacion/gestion de equipo)
CREATE TABLE supervision_medica (
id_supervision INT AUTO_INCREMENT PRIMARY KEY,
id_empleado INT NOT NULL,
id_medico INT NOT NULL,
fecha_inicio DATE NOT NULL,
fecha_fin DATE NULL,
CONSTRAINT fk_sup_empleado FOREIGN KEY (id_empleado) REFERENCES empleados(id_empleado),
CONSTRAINT fk_sup_medico FOREIGN KEY (id_medico) REFERENCES medicos(id_medico),
CONSTRAINT chk_sup_fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)
);

-- 9. Pacientes
CREATE TABLE pacientes (
id_paciente INT AUTO_INCREMENT PRIMARY KEY,
id_persona INT NOT NULL UNIQUE,
id_medico_asignado INT NOT NULL,
num_historia_clinica VARCHAR(30) NOT NULL UNIQUE,
fecha_alta DATE NOT NULL,
CONSTRAINT fk_pacientes_persona FOREIGN KEY (id_persona) REFERENCES personas(id_persona),
CONSTRAINT fk_pacientes_medico FOREIGN KEY (id_medico_asignado) REFERENCES medicos(id_medico)
);

-- 10. Atenciones / consultas realizadas a pacientes
CREATE TABLE atenciones_medicas (
id_atencion INT AUTO_INCREMENT PRIMARY KEY,
id_paciente INT NOT NULL,
id_medico INT NOT NULL,
fecha_atencion DATETIME NOT NULL,
motivo VARCHAR(255),
CONSTRAINT fk_atenciones_paciente FOREIGN KEY (id_paciente) REFERENCES pacientes(id_paciente),
CONSTRAINT fk_atenciones_medico FOREIGN KEY (id_medico) REFERENCES medicos(id_medico)
);

-- 11. Vacaciones planificadas y disfrutadas (medicos y empleados)
CREATE TABLE vacaciones (
id_vacacion INT AUTO_INCREMENT PRIMARY KEY,
tipo_persona ENUM('MEDICO', 'EMPLEADO') NOT NULL,
id_medico INT NULL,
id_empleado INT NULL,
fecha_inicio DATE NOT NULL,
fecha_fin DATE NOT NULL,
dias_totales INT NOT NULL,
estado ENUM('PLANIFICADA', 'DISFRUTADA') NOT NULL,
CONSTRAINT fk_vac_medico FOREIGN KEY (id_medico) REFERENCES medicos(id_medico),
CONSTRAINT fk_vac_empleado FOREIGN KEY (id_empleado) REFERENCES empleados(id_empleado),
CONSTRAINT chk_vac_fechas CHECK (fecha_fin >= fecha_inicio),
CONSTRAINT chk_vac_dias CHECK (dias_totales > 0),
CONSTRAINT chk_vac_dueno CHECK (
(tipo_persona = 'MEDICO' AND id_medico IS NOT NULL AND id_empleado IS NULL) OR
(tipo_persona = 'EMPLEADO' AND id_empleado IS NOT NULL AND id_medico IS NULL)
)
);

