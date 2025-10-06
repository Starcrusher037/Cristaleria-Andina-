--DROPS PARA ELIMINACION DE TABLAS Y CONTRAINTS 
DROP TABLE tipo_maquina CASCADE CONSTRAINTS;
DROP TABLE region CASCADE CONSTRAINTS;
DROP TABLE salud CASCADE CONSTRAINTS;
DROP TABLE afp CASCADE CONSTRAINTS;
DROP TABLE jornada CASCADE CONSTRAINTS;
DROP TABLE certificacion CASCADE CONSTRAINTS;
DROP TABLE comuna CASCADE CONSTRAINTS;
DROP TABLE planta CASCADE CONSTRAINTS;
DROP TABLE maquinaria CASCADE CONSTRAINTS;
DROP TABLE empleado CASCADE CONSTRAINTS;
DROP TABLE planificacion_turno CASCADE CONSTRAINTS;
DROP TABLE jefe CASCADE CONSTRAINTS;
DROP TABLE operario CASCADE CONSTRAINTS;
DROP TABLE mantenedor CASCADE CONSTRAINTS;
DROP TABLE orden_mantencion CASCADE CONSTRAINTS;
DROP TABLE certificacion_empleado CASCADE CONSTRAINTS;
DROP SEQUENCE se_region_id_region;

--CREACION DE ENTIDADDES FUERTES INDEPENDIENTES
CREATE TABLE tipo_maquina(
    id_tipo_maquina NUMBER(2) PRIMARY KEY,
    nombre_tipo_maquina VARCHAR2(30) NOT NULL,
    CONSTRAINT uk_nombre_tipo_un UNIQUE(nombre_tipo_maquina)
);

CREATE TABLE region(
    id_region NUMBER(4) PRIMARY KEY,
    nombre_region VARCHAR2(40) NOT NULL,
    CONSTRAINT uk_region_nombre_unico UNIQUE (nombre_region)
);

CREATE TABLE salud(
    id_salud NUMBER(4) PRIMARY KEY,
    nombre_salud VARCHAR2(40) NOT NULL,
    CONSTRAINT uk_salud_nombre_unico UNIQUE(nombre_salud)
);

CREATE TABLE afp(
    id_afp NUMBER(4) PRIMARY KEY,
    nombre_afp VARCHAR2(40) NOT NULL,
    CONSTRAINT uk_afp_nombre_unico UNIQUE(nombre_afp)
);

CREATE TABLE jornada(
    id_jornada number(3) PRIMARY KEY,
    nombre_jornada VARCHAR2(6) NOT NULL,
    hora_inicio CHAR(5) NOT NULL,
    hora_termino CHAR(5) NOT NULL,
    CONSTRAINT ck_nombre_turno Check(nombre_jornada IN ('Diurno','Tarde','Noche')),
    CONSTRAINT ck_formato_hora_inicio CHECK(REGEXP_LIKE(hora_inicio, '^(0[0-9]|1[0-9]|2[0-3]):[0-5][0-9]$')),
    CONSTRAINT ck_formato_hora_termino CHECK(REGEXP_LIKE(hora_termino,'^(0[0-9]|1[0-9]|2[0-3]):[0-5][0-9]'))
);


--CREACION DE ENTIDADES FUERTES DEPENDIENTES
CREATE TABLE certificacion(
    id_certificacion NUMBER(4) PRIMARY KEY,
    nombre_certificado VARCHAR2(40),
    CONSTRAINT uk_certificacion_nom_certif UNIQUE(nombre_certificado)
);

CREATE TABLE comuna(  
    id_comuna NUMBER(4) GENERATED ALWAYS AS IDENTITY START WITH 1050 INCREMENT BY 5,
    nombre_comuna VARCHAR2(40) NOT NULL,
    id_region NUMBER(4) NOT NULL,
    CONSTRAINT fk_comuna_id_region FOREIGN KEY(id_region) REFERENCES region(id_region),
    CONSTRAINT pk_comuna PRIMARY KEY(id_comuna,id_region) --PK COMPUESTA
);

CREATE TABLE planta(
    id_planta NUMBER(4) PRIMARY KEY,
    nombre_planta VARCHAR2(50) NOT NULL,
    direccion VARCHAR2(50) NOT NULL,
    id_comuna NUMBER(4) NOT NULL,
    id_region NUMBER(4) NOT NULL,
    CONSTRAINT fk_planta_comuna_region FOREIGN KEY(id_comuna,id_region) REFERENCES comuna(id_comuna,id_region),--REFERENCIA A UNA PK COMPUESTA
    CONSTRAINT uk_direccion_unica UNIQUE(direccion)
);

CREATE TABLE maquinaria(
    id_maquina NUMBER(4) NOT NULL,
    nombre_maquina VARCHAR2(30) NOT NULL,
    modelo VARCHAR2(16),                                            
    estado_activo CHAR(1) NOT NULL,
    id_planta NUMBER(4) NOT NULL,
    id_tipo_maquina NUMBER(2) NOT NULL,
    CONSTRAINT fk_maquinaria_planta FOREIGN KEY(id_planta) REFERENCES planta(id_planta),
    CONSTRAINT fk_maq_nombre_tipo FOREIGN KEY(id_tipo_maquina) REFERENCES tipo_maquina(id_tipo_maquina),
    CONSTRAINT pk_maquinaria PRIMARY KEY(id_maquina,id_planta), --PK COMPUESTA
    CONSTRAINT uk_nombre_maq_unico UNIQUE(nombre_maquina)
);

CREATE TABLE empleado(
    id_empleado NUMBER(6) PRIMARY KEY,
    rut NUMBER(8) NOT NULL,
    primer_nombre VARCHAR2(30) NOT NULL,
    segundo_nombre VARCHAR2(30) NOT NULL,
    ap_paterno VARCHAR2(30) NOT NULL,
    ap_materno VARCHAR2(30) NOT NULL,
    fecha_contrato DATE NOT NULL,
    sueldo_base NUMBER(7) NOT NULL,
    estado_activo CHAR(1)  DEFAULT 'S' NOT NULL, --CAMPO POR DEFECTO EN S
    id_afp NUMBER(4) NOT NULL,
    id_salud NUMBER(4) NOT NULL,
    id_planta NUMBER(4) NOT NULL,
    CONSTRAINT fk_empleado_afp FOREIGN KEY(id_afp) REFERENCES afp(id_afp),
    CONSTRAINT fk_empleado_salud FOREIGN KEY(id_salud) REFERENCES salud(id_salud),
    CONSTRAINT fk_empleado_planta FOREIGN KEY(id_planta) REFERENCES planta(id_planta),
    CONSTRAINT uk_rut_unico UNIQUE(rut),
    CONSTRAINT ck_sueldo_minimo CHECK(sueldo_base > 500000),  --SIMULACION DE MONTO MINIMO LEGAL
    CONSTRAINT ck_estado_empleado CHECK(estado_activo IN ('S','N'))
);

CREATE TABLE planificacion_turno(
    fecha_coordinacion DATE NOT NULL,
    rol_en_turno VARCHAR2(20),
    id_jornada NUMBER(3) NOT NULL,
    id_empleado NUMBER(6) NOT NULL,
    id_maquina NUMBER(4) NOT NULL,
    id_planta NUMBER(4) NOT NULL,
    CONSTRAINT fk_planif_turno_jornada FOREIGN KEY(id_jornada) REFERENCES jornada(id_jornada),
    CONSTRAINT fk_planif_empleado FOREIGN KEY(id_empleado) REFERENCES empleado(id_empleado),
    CONSTRAINT fk_planif_maquina FOREIGN KEY(id_maquina,id_planta) REFERENCES maquinaria(id_maquina,id_planta), --REFERENCIA A PK COMPUESTA
    CONSTRAINT pk_planificacion_turno PRIMARY KEY(fecha_coordinacion,id_jornada,id_empleado) --PK COMPUESTA
);

CREATE TABLE jefe(                         --SUBTIPO DE EMPLEADO
    id_empleado NUMBER(6) PRIMARY KEY,
    area_responsable VARCHAR2(30) NOT NULL,
    max_personal_a_cargo NUMBER(2) NOT NULL,
    CONSTRAINT fk_jefe_empleado FOREIGN KEY(id_empleado) REFERENCES empleado(id_empleado),
    CONSTRAINT uk_area_a_cargo_unica UNIQUE(area_responsable),
    CONSTRAINT ck_max_personal CHECK(max_personal_a_cargo BETWEEN 5 AND 40) --ESTABLECIMOS UN MIN Y MAX DE PERSONAL A CARGO
);

CREATE TABLE operario(                     --SUBTIPO DE EMPLEADO
    id_empleado NUMBER(6) PRIMARY KEY,
    categoria VARCHAR2(20) NOT NULL,
    horas_autorizadas NUMBER(2) DEFAULT 8 NOT NULL,  --8HRS AUTORIZADAS POR DEFECTO
    CONSTRAINT fk_operario_empleado FOREIGN KEY(id_empleado) REFERENCES empleado(id_empleado),
    CONSTRAINT ck_categoria_operario CHECK(categoria IN ('Frio','Caliente','Inspeccion')),
    CONSTRAINT ck_horas_autorizadas CHECK(horas_autorizadas BETWEEN 4 AND 12) --SE AGREGA CK PARA CONTROL DE HORAS
);

CREATE TABLE mantenedor(                    --SUBTIPO DE EMPLEADO
     id_empleado NUMBER(6) PRIMARY KEY,
     especialidad VARCHAR2(30) NOT NULL,
     nivel_certificacion NUMBER(3) NOT NULL,
     tiempo_respuesta NUMBER(2) NOT NULL,
     CONSTRAINT fk_mantenedor_empleado FOREIGN KEY(id_empleado) REFERENCES empleado(id_empleado),
     CONSTRAINT ck_nivel_certificacion CHECK(nivel_certificacion IN (1,2,3)), --SE ESTABLECEN 3 NIVELES DE CERTIFICACION
     CONSTRAINT ck_tiempo_respuesta CHECK(tiempo_respuesta BETWEEN 1 AND 72) --SE DEFINE UN RANGO DE 1 A 72 HRS PARA RESPUESTA.
);

CREATE TABLE orden_mantencion(
    id_mantencion NUMBER(5) PRIMARY KEY,
    fecha_programada DATE NOT NULL,
    fecha_ejecucion DATE NOT NULL,
    descripcion VARCHAR2(300) NOT NULL,
    id_empleado NUMBER(6) NOT NULL,   
    id_maquina NUMBER(4) NOT NULL,
    id_planta NUMBER(4) NOT NULL,
    CONSTRAINT fk_orden_mant_empleado FOREIGN KEY(id_empleado) REFERENCES empleado(id_empleado),
    CONSTRAINT fk_orden_mant_maquina FOREIGN KEY(id_maquina,id_planta) REFERENCES maquinaria(id_maquina,id_planta),
    CONSTRAINT ck_validar_f_ejecucion CHECK(fecha_ejecucion >= fecha_programada)
    );

CREATE TABLE certificacion_empleado(
    id_empleado NUMBER(6) NOT NULL,
    id_certificado NUMBER(4) NOT NULL,
    CONSTRAINT fk_certif_emp_emp FOREIGN KEY(id_empleado) REFERENCES empleado(id_empleado),
    CONSTRAINT fk_certif_emp_certif FOREIGN KEY(id_certificado) REFERENCES certificacion(id_certificacion),
    CONSTRAINT pk_certif_empleado PRIMARY KEY(id_empleado,id_certificado)
);

--SECUENCIA PARA ID_REGION
CREATE SEQUENCE se_region_id_region
START WITH 21 INCREMENT BY 1;


--POBLAMIENTO DE DATOS EN TABLAS(REGION,COMUNA,PLANTA,TURNO)
--TABLA REGION
INSERT INTO region VALUES(se_region_id_region.NEXTVAL,'Valparaiso');
INSERT INTO region VALUES(se_region_id_region.NEXTVAL,'Metropolitana');

--TABLA COMUNA
INSERT INTO comuna (nombre_comuna,id_region) VALUES ('Quilpue',21);
INSERT INTO comuna (nombre_comuna,id_region) VALUES ('Maipu',22);

--TABLA PLANTA
INSERT INTO planta (id_planta, nombre_planta, direccion, id_comuna, id_region) 
VALUES(45, 'Planta Oriente', 'Camino Industrial 1234',1050,21);
INSERT INTO planta (id_planta, nombre_planta, direccion, id_comuna, id_region) 
VALUES(46, 'Planta Costa', 'Av. Vidriera 890',1055,22);

--TABLA TURNO
INSERT INTO jornada VALUES(700, 'Diurno', '07:00', '15:00');
INSERT INTO jornada VALUES(150, 'Tarde', '15:00', '23:00');
INSERT INTO jornada VALUES(230, 'Noche', '23:00', '07:00');


--INFORME #1
SELECT id_jornada||'  '||nombre_jornada AS "Turno",hora_inicio AS "Entrada",hora_termino AS "Salida" 
FROM jornada WHERE (hora_inicio > '20:00') 
ORDER BY hora_inicio DESC;

--INFORME #2
SELECT id_jornada||'  '||nombre_jornada AS "Turno",hora_inicio AS "Entrada",hora_termino AS "Salida" 
FROM jornada WHERE hora_inicio BETWEEN '06:00' AND '14:59' 
ORDER BY hora_inicio DESC;
