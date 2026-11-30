USE centro_salud;

-- Numero de pacientes atendidos por cada medico
SELECT m.id_medico, p.nombre, p.apellidos, COUNT(DISTINCT a.id_paciente) AS pacientes_atendidos
FROM medicos m
INNER JOIN personas p ON m.id_persona = p.id_persona
LEFT JOIN atenciones_medicas a ON m.id_medico = a.id_medico
GROUP BY m.id_medico, p.nombre, p.apellidos
ORDER BY pacientes_atendidos DESC;


-- Total de dias de vacaciones planificadas y disfrutadas por cada empleado
SELECT e.id_empleado, p.nombre, p.apellidos,
COALESCE(SUM(CASE WHEN v.estado = 'PLANIFICADA' THEN v.dias_totales ELSE 0 END), 0) AS dias_planificados,
COALESCE(SUM(CASE WHEN v.estado = 'DISFRUTADA' THEN v.dias_totales ELSE 0 END), 0) AS dias_disfrutados
FROM empleados e
INNER JOIN personas p ON e.id_persona = p.id_persona
LEFT JOIN vacaciones v ON e.id_empleado = v.id_empleado AND v.tipo_persona = 'EMPLEADO'
GROUP BY e.id_empleado, p.nombre, p.apellidos
ORDER BY e.id_empleado;

-- Medicos con mayor cantidad de horas de consulta en la semana
SELECT m.id_medico, p.nombre, p.apellidos,
ROUND(COALESCE(SUM(TIMESTAMPDIFF(MINUTE, h.hora_inicio, h.hora_fin) / 60.0), 0), 2) AS horas_semanales
FROM medicos m
INNER JOIN personas p ON m.id_persona = p.id_persona
LEFT JOIN horarios_consulta h ON m.id_medico = h.id_medico
GROUP BY m.id_medico, p.nombre, p.apellidos
ORDER BY horas_semanales DESC;

-- Numero de sustituciones realizadas por cada medico sustituto
SELECT m.id_medico, p.nombre, p.apellidos, COUNT(s.id_sustitucion) AS total_sustituciones
FROM medicos m
INNER JOIN personas p ON m.id_persona = p.id_persona
LEFT JOIN sustituciones s ON m.id_medico = s.id_medico_sustituto
WHERE m.tipo_medico = 'SUSTITUTO'
GROUP BY m.id_medico, p.nombre, p.apellidos
ORDER BY total_sustituciones DESC;

-- Numero de medicos que estan actualmente en sustitucion
SELECT COUNT(DISTINCT id_medico_sustituido) AS medicos_en_sustitucion
FROM sustituciones
WHERE CURDATE() BETWEEN fecha_inicio AND fecha_fin;

-- Horas totales de consulta por medico por dia de la semana
SELECT m.id_medico, p.nombre, p.apellidos, h.dia_semana,
ROUND(SUM(TIMESTAMPDIFF(MINUTE, h.hora_inicio, h.hora_fin) / 60.0), 2) AS total_horas
FROM medicos m
INNER JOIN personas p ON m.id_persona = p.id_persona
INNER JOIN horarios_consulta h ON m.id_medico = h.id_medico
GROUP BY m.id_medico, p.nombre, p.apellidos, h.dia_semana
ORDER BY m.id_medico, FIELD(h.dia_semana, 'LUNES', 'MARTES', 'MIERCOLES', 'JUEVES', 'VIERNES', 'SABADO', 'DOMINGO');

-- Medico con mayor cantidad de pacientes asignados
SELECT m.id_medico, p.nombre, p.apellidos, COUNT(pac.id_paciente) AS pacientes_asignados
FROM medicos m
INNER JOIN personas p ON m.id_persona = p.id_persona
LEFT JOIN pacientes pac ON m.id_medico = pac.id_medico_asignado
GROUP BY m.id_medico, p.nombre, p.apellidos
ORDER BY pacientes_asignados DESC
LIMIT 1;

-- Empleados con mas de 10 dias de vacaciones disfrutadas
SELECT e.id_empleado, p.nombre, p.apellidos, SUM(v.dias_totales) AS dias_disfrutados
FROM empleados e
INNER JOIN personas p ON e.id_persona = p.id_persona
INNER JOIN vacaciones v ON e.id_empleado = v.id_empleado
WHERE v.tipo_persona = 'EMPLEADO' AND v.estado = 'DISFRUTADA'
GROUP BY e.id_empleado, p.nombre, p.apellidos
HAVING SUM(v.dias_totales) > 10
ORDER BY dias_disfrutados DESC;

-- Medicos que actualmente estan realizando una sustitucion
SELECT DISTINCT ms.id_medico, ps.nombre, ps.apellidos, s.id_medico_sustituido, s.fecha_inicio, s.fecha_fin
FROM sustituciones s
INNER JOIN medicos ms ON s.id_medico_sustituto = ms.id_medico
INNER JOIN personas ps ON ms.id_persona = ps.id_persona
WHERE CURDATE() BETWEEN s.fecha_inicio AND s.fecha_fin
ORDER BY ps.apellidos ASC;

-- Promedio de horas de consulta por medico por dia de la semana
SELECT m.id_medico, p.nombre, p.apellidos, h.dia_semana,
ROUND(AVG(TIMESTAMPDIFF(MINUTE, h.hora_inicio, h.hora_fin) / 60.0), 2) AS promedio_horas
FROM medicos m
INNER JOIN personas p ON m.id_persona = p.id_persona
INNER JOIN horarios_consulta h ON m.id_medico = h.id_medico
GROUP BY m.id_medico, p.nombre, p.apellidos, h.dia_semana
ORDER BY m.id_medico, FIELD(h.dia_semana, 'LUNES', 'MARTES', 'MIERCOLES', 'JUEVES', 'VIERNES', 'SABADO', 'DOMINGO');

-- Empleados con mayor numero de pacientes atendidos por los medicos bajo su supervision
SELECT e.id_empleado, p.nombre, p.apellidos, COUNT(DISTINCT a.id_paciente) AS pacientes_atendidos
FROM empleados e
INNER JOIN personas p ON e.id_persona = p.id_persona
INNER JOIN supervision_medica sm ON e.id_empleado = sm.id_empleado
INNER JOIN atenciones_medicas a ON sm.id_medico = a.id_medico
GROUP BY e.id_empleado, p.nombre, p.apellidos
ORDER BY pacientes_atendidos DESC;

-- Medicos con mas de 5 pacientes y total de horas de consulta en la semana
SELECT m.id_medico, p.nombre, p.apellidos, COUNT(DISTINCT pac.id_paciente) AS total_pacientes,
ROUND(COALESCE(h_sem.horas_semanales, 0), 2) AS horas_semanales
FROM medicos m
INNER JOIN personas p ON m.id_persona = p.id_persona
LEFT JOIN pacientes pac ON m.id_medico = pac.id_medico_asignado
LEFT JOIN (
SELECT id_medico, SUM(TIMESTAMPDIFF(MINUTE, hora_inicio, hora_fin) / 60.0) AS horas_semanales
FROM horarios_consulta
GROUP BY id_medico
) h_sem ON m.id_medico = h_sem.id_medico
GROUP BY m.id_medico, p.nombre, p.apellidos, h_sem.horas_semanales
HAVING COUNT(DISTINCT pac.id_paciente) > 5
ORDER BY total_pacientes DESC;

-- Total de dias de vacaciones planificadas y disfrutadas por cada tipo de empleado
SELECT te.nombre AS tipo_empleado,
COALESCE(SUM(CASE WHEN v.estado = 'PLANIFICADA' THEN v.dias_totales ELSE 0 END), 0) AS dias_planificados,
COALESCE(SUM(CASE WHEN v.estado = 'DISFRUTADA' THEN v.dias_totales ELSE 0 END), 0) AS dias_disfrutados
FROM tipos_empleado te
LEFT JOIN empleados e ON te.id_tipo_empleado = e.id_tipo_empleado
LEFT JOIN vacaciones v ON e.id_empleado = v.id_empleado AND v.tipo_persona = 'EMPLEADO'
GROUP BY te.id_tipo_empleado, te.nombre
ORDER BY te.nombre;

-- Total de pacientes por cada tipo de medico
SELECT m.tipo_medico, COUNT(pac.id_paciente) AS total_pacientes
FROM medicos m
LEFT JOIN pacientes pac ON m.id_medico = pac.id_medico_asignado
GROUP BY m.tipo_medico
ORDER BY total_pacientes DESC;

-- Total de horas de consulta por medico y dia de la semana
SELECT m.id_medico, p.nombre, p.apellidos, h.dia_semana,
ROUND(SUM(TIMESTAMPDIFF(MINUTE, h.hora_inicio, h.hora_fin) / 60.0), 2) AS total_horas
FROM medicos m
INNER JOIN personas p ON m.id_persona = p.id_persona
INNER JOIN horarios_consulta h ON m.id_medico = h.id_medico
GROUP BY m.id_medico, p.nombre, p.apellidos, h.dia_semana
ORDER BY p.apellidos, FIELD(h.dia_semana, 'LUNES', 'MARTES', 'MIERCOLES', 'JUEVES', 'VIERNES', 'SABADO', 'DOMINGO');

-- Numero de sustituciones por tipo de medico
SELECT m.tipo_medico, COUNT(s.id_sustitucion) AS numero_sustituciones
FROM medicos m
LEFT JOIN sustituciones s ON m.id_medico = s.id_medico_sustituto
GROUP BY m.tipo_medico
ORDER BY numero_sustituciones DESC;

-- Total de pacientes por medico y por especialidad
SELECT m.id_medico, p.nombre, p.apellidos, e.nombre AS especialidad, COUNT(pac.id_paciente) AS total_pacientes
FROM medicos m
INNER JOIN personas p ON m.id_persona = p.id_persona
INNER JOIN especialidades e ON m.id_especialidad = e.id_especialidad
LEFT JOIN pacientes pac ON m.id_medico = pac.id_medico_asignado
GROUP BY m.id_medico, p.nombre, p.apellidos, e.nombre
ORDER BY e.nombre, total_pacientes DESC;

-- Empleados y medicos con mas de 20 dias de vacaciones planificadas
SELECT 'EMPLEADO' AS rol, p.nombre, p.apellidos, SUM(v.dias_totales) AS dias_planificados
FROM empleados e
INNER JOIN personas p ON e.id_persona = p.id_persona
INNER JOIN vacaciones v ON e.id_empleado = v.id_empleado
WHERE v.tipo_persona = 'EMPLEADO' AND v.estado = 'PLANIFICADA'
GROUP BY e.id_empleado, p.nombre, p.apellidos
HAVING SUM(v.dias_totales) > 20
UNION ALL
SELECT 'MEDICO' AS rol, p.nombre, p.apellidos, SUM(v.dias_totales) AS dias_planificados
FROM medicos m
INNER JOIN personas p ON m.id_persona = p.id_persona
INNER JOIN vacaciones v ON m.id_medico = v.id_medico
WHERE v.tipo_persona = 'MEDICO' AND v.estado = 'PLANIFICADA'
GROUP BY m.id_medico, p.nombre, p.apellidos
HAVING SUM(v.dias_totales) > 20
ORDER BY dias_planificados DESC;

-- Medicos con el mayor numero de pacientes actualmente en sustitucion
SELECT m.id_medico AS id_medico_sustituido, p.nombre, p.apellidos, COUNT(pac.id_paciente) AS pacientes_en_sustitucion
FROM sustituciones s
INNER JOIN medicos m ON s.id_medico_sustituido = m.id_medico
INNER JOIN personas p ON m.id_persona = p.id_persona
LEFT JOIN pacientes pac ON m.id_medico = pac.id_medico_asignado
WHERE CURDATE() BETWEEN s.fecha_inicio AND s.fecha_fin
GROUP BY m.id_medico, p.nombre, p.apellidos
ORDER BY pacientes_en_sustitucion DESC;

-- Total de horas de consulta por especialidad y dia de la semana
SELECT e.nombre AS especialidad, h.dia_semana,
ROUND(SUM(TIMESTAMPDIFF(MINUTE, h.hora_inicio, h.hora_fin) / 60.0), 2) AS total_horas
FROM especialidades e
INNER JOIN medicos m ON e.id_especialidad = m.id_especialidad
INNER JOIN horarios_consulta h ON m.id_medico = h.id_medico
GROUP BY e.nombre, h.dia_semana
ORDER BY e.nombre, FIELD(h.dia_semana, 'LUNES', 'MARTES', 'MIERCOLES', 'JUEVES', 'VIERNES', 'SABADO', 'DOMINGO');

