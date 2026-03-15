import bcrypt from 'bcrypt';
import pool from '../database.js';

async function crearUsuarioAdmin() {
    try {
        console.log('Creando usuario administrador...\n');

        // Verificar que existan los roles
        const roles = await pool.query('SELECT id_rol, nombre FROM rol ORDER BY id_rol');

        if (roles.rows.length === 0) {
            console.log('No hay roles en la BD. Insertando roles...');
            await pool.query(`
                INSERT INTO rol (nombre, descripcion) VALUES
                    ('Administrador del Sistema', 'Acceso total al sistema'),
                    ('Supervisor', 'Puede supervisar y validar datos'),
                    ('Operador', 'Puede digitalizar actas y capturar datos'),
                    ('Delegado de Mesa', 'Acceso a una mesa especifica'),
                    ('Jefe de Recinto', 'Acceso a un recinto completo')
                ON CONFLICT (nombre) DO NOTHING
            `);
            console.log('Roles insertados.\n');
        }

        // Obtener rol administrador
        const rolAdmin = await pool.query(
            "SELECT id_rol FROM rol WHERE nombre = 'Administrador del Sistema'"
        );

        if (rolAdmin.rows.length === 0) {
            throw new Error('No se encontro el rol Administrador del Sistema');
        }

        const idRolAdmin = rolAdmin.rows[0].id_rol;

        // Verificar si ya existe el usuario
        const existe = await pool.query(
            "SELECT id_usuario FROM usuario WHERE nombre_usuario = 'admin'"
        );

        if (existe.rows.length > 0) {
            console.log('El usuario "admin" ya existe. Actualizando contrasena...');
            const hash = await bcrypt.hash('admin123', 10);
            await pool.query(
                'UPDATE usuario SET contrasena = $1, id_rol = $2, fecha_fin = NULL WHERE nombre_usuario = $3',
                [hash, idRolAdmin, 'admin']
            );
            console.log('Contrasena actualizada.\n');
        } else {
            const hash = await bcrypt.hash('admin123', 10);
            await pool.query(
                'INSERT INTO usuario (nombre_usuario, contrasena, id_rol) VALUES ($1, $2, $3)',
                ['admin', hash, idRolAdmin]
            );
            console.log('Usuario creado.\n');
        }

        console.log('========================================');
        console.log(' CREDENCIALES DE ACCESO');
        console.log('========================================');
        console.log('');
        console.log('  Usuario:    admin');
        console.log('  Contrasena: admin123');
        console.log('  Rol:        Administrador del Sistema');
        console.log('');
        console.log('========================================');

        process.exit(0);
    } catch (error) {
        console.error('Error:', error.message);
        process.exit(1);
    }
}

crearUsuarioAdmin();
