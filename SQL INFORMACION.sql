USE centro_salud;

INSERT INTO especialidades (nombre, descripcion) VALUES
('Medicina General', 'Consulta general'),
('Pediatria', 'Consulta infantil');

INSERT INTO tipos_empleado (codigo, nombre) VALUES
('ATS', 'Enfermeria'),
('ADMINISTRATIVO', 'Administracion');

INSERT INTO personas (dni, nombre, apellidos, telefono, email, direccion) VALUES
('101', 'Laura', 'Gomez', '600101', 'laura@salud.es', 'Calle 1'),
('102', 'Carlos', 'Mendez', '600102', 'carlos@salud.es', 'Calle 2'),
('103', 'Javier', 'Rios', '600103', 'javier@salud.es', 'Calle 3'),
('201', 'Marta', 'Blanco', '600201', 'marta@salud.es', 'Calle 4'),
('202', 'Luis', 'Ortiz', '600202', 'luis@salud.es', 'Calle 5'),
('301', 'Mateo', 'Lara', '600301', 'mateo@mail.com', 'Calle 6'),
('302', 'Valeria', 'Ramos', '600302', 'valeria@mail.com', 'Calle 7'),
('303', 'Lucas', 'Iglesias', '600303', 'lucas@mail.com', 'Calle 8'),
('304', 'Camila', 'Prieto', '600304', 'camila@mail.com', 'Calle 9'),
('305', 'Daniel', 'Cabrera', '600305', 'daniel@mail.com', 'Calle 10'),
('306', 'Lucia', 'Herrero', '600306', 'lucia@mail.com', 'Calle 11');

INSERT INTO medicos (id_persona, id_especialidad, num_colegiado, tipo_medico, activo) VALUES
(1, 1, 'COL-1', 'TITULAR', TRUE),
(2, 2, 'COL-2', 'INTERINO', TRUE),
(3, 1, 'COL-3', 'SUSTITUTO', TRUE);

INSERT INTO horarios_consulta (id_medico, dia_semana, hora_inicio, hora_fin) VALUES
(1, 'LUNES', '08:00:00', '14:00:00'),
(1, 'MIERCOLES', '08:00:00', '12:00:00'),
(2, 'MARTES', '09:00:00', '15:00:00'),
(3, 'JUEVES', '14:00:00', '20:00:00');

INSERT INTO sustituciones (id_medico_sustituto, id_medico_sustituido, fecha_inicio, fecha_fin, motivo) VALUES
(3, 1, DATE_SUB(CURDATE(), INTERVAL 2 DAY), DATE_ADD(CURDATE(), INTERVAL 5 DAY), 'Vacaciones');

INSERT INTO empleados (id_persona, id_tipo_empleado, fecha_contratacion, activo) VALUES
(4, 2, '2022-01-10', TRUE),
(5, 1, '2021-05-01', TRUE);

INSERT INTO supervision_medica (id_empleado, id_medico, fecha_inicio, fecha_fin) VALUES
(1, 1, '2023-01-01', '2026-12-31'),
(2, 2, '2023-01-01', '2026-12-31');

INSERT INTO pacientes (id_persona, id_medico_asignado, num_historia_clinica, fecha_alta) VALUES
(6, 1, 'HC-1', '2024-01-10'),
(7, 1, 'HC-2', '2024-01-11'),
(8, 1, 'HC-3', '2024-01-12'),
(9, 1, 'HC-4', '2024-01-13'),
(10, 1, 'HC-5', '2024-01-14'),
(11, 1, 'HC-6', '2024-01-15');

INSERT INTO atenciones_medicas (id_paciente, id_medico, fecha_atencion, motivo) VALUES
(1, 1, '2024-01-07 10:00:00', 'Control'),
(2, 3, '2024-01-05 11:00:00', 'Consulta en sustitucion'),
(3, 2, '2024-01-02 09:00:00', 'Pediatria');

INSERT INTO vacaciones (tipo_persona, id_medico, id_empleado, fecha_inicio, fecha_fin, dias_totales, estado) VALUES
('EMPLEADO', NULL, 1, '2026-01-10', '2026-01-22', 12, 'DISFRUTADA'),
('EMPLEADO', NULL, 2, '2026-07-01', '2026-07-25', 25, 'PLANIFICADA'),
('MEDICO', 1, NULL , '2026-06-01', '2026-06-25', 25, 'PLANIFICADA');
