-- =====================================================================
-- Script 00 (opcional): borra las tablas para empezar de cero.
-- EJECUTAR CONECTADO COMO: POLI01. Se borra en orden inverso a la creacion.
-- =====================================================================
DROP TABLE historico       CASCADE CONSTRAINTS PURGE;
DROP TABLE empleados       CASCADE CONSTRAINTS PURGE;
DROP TABLE departamentos   CASCADE CONSTRAINTS PURGE;
DROP TABLE localizaciones  CASCADE CONSTRAINTS PURGE;
DROP TABLE ciudades        CASCADE CONSTRAINTS PURGE;
DROP TABLE cargos          CASCADE CONSTRAINTS PURGE;
DROP TABLE paises          CASCADE CONSTRAINTS PURGE;
