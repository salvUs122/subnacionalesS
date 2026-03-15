import React from 'react';
import { useNavigate, useLocation } from 'react-router-dom';
import { LogOut, UserCircle, ChevronRight, X } from 'lucide-react';
import { MENU_ITEMS } from '../config/navigation';

const Sidebar = ({ isOpen, onClose }) => {
    const navigate = useNavigate();
    const location = useLocation();

    // Recuperar sesion del usuario
    const user = JSON.parse(localStorage.getItem('usuario')) || {
        nombre_usuario: 'Usuario',
        id_rol: 999,
        rol: 'Invitado'
    };

    // Filtrar opciones de menu por ID de rol (más confiable que por nombre)
    const menuPermitido = MENU_ITEMS.filter(item => 
        item.rolesId ? item.rolesId.includes(user.id_rol) : item.roles.includes(user.rol)
    );

    // Determinar si es admin u operador
    const esAdmin = user.id_rol === 1;
    const esOperador = user.id_rol === 2;

    // Debug logging
    console.log('=== Sidebar Debug ===');
    console.log('Usuario:', user);
    console.log('ID Rol:', user.id_rol);
    console.log('Nombre Rol:', user.rol);
    console.log('esAdmin (id_rol===1):', esAdmin);
    console.log('esOperador (id_rol===2):', esOperador);
    console.log('menuPermitido:', menuPermitido);


    return (
        <div className="h-screen w-72 bg-gradient-to-b from-gray-50 to-white border-r border-gray-200 flex flex-col shadow-xl overflow-hidden">
            
            {/* Header Institucional */}
            <div className="relative bg-gradient-to-br from-[#B91C1C] via-[#7F1D1D] to-[#B91C1C] px-4 sm:px-6 py-6 sm:py-8 overflow-hidden flex-shrink-0">
                {/* Patrón decorativo de fondo */}
                <div className="absolute inset-0 opacity-10">
                    <div className="absolute top-0 right-0 w-40 h-40 bg-white rounded-full -translate-y-20 translate-x-20"></div>
                    <div className="absolute bottom-0 left-0 w-32 h-32 bg-white rounded-full translate-y-16 -translate-x-16"></div>
                </div>

                {/* Logo y título */}
                <div className="relative z-10 flex items-center justify-between">
                    <div className="flex items-center gap-2 sm:gap-3">
                        <div className="w-10 h-10 sm:w-12 sm:h-12 bg-white rounded-xl flex items-center justify-center shadow-lg p-1 sm:p-1.5 overflow-hidden flex-shrink-0">
                            <img src="/Logo.png" alt="UNIDOS" className="w-full h-full object-contain" />
                        </div>
                        <div>
                            <h1 className="text-white font-bold text-lg sm:text-xl tracking-tight">
                                UNIDOS
                            </h1>
                            <p className="text-white/80 text-xs font-medium">Sistema Electoral 2026</p>
                        </div>
                    </div>
                    {/* Botón cerrar en móvil */}
                    {isOpen && (
                        <button
                            onClick={onClose}
                            className="md:hidden text-white hover:bg-white/20 p-2 rounded-lg transition-colors"
                        >
                            <X size={20} />
                        </button>
                    )}
                </div>
            </div>

            {/* Perfil de Usuario */}
            <div className="px-3 sm:px-4 py-4 sm:py-5 border-b border-gray-200 flex-shrink-0">
                <div className="bg-gradient-to-br from-gray-50 to-white border border-gray-200 rounded-xl p-3 sm:p-4 shadow-sm">
                    <div className="flex items-center gap-2 sm:gap-3 min-w-0">
                        <div className="w-10 h-10 sm:w-12 sm:h-12 bg-gradient-to-br from-[#B91C1C] to-[#7F1D1D] rounded-xl flex items-center justify-center shadow-md flex-shrink-0">
                            <UserCircle className="w-6 h-6 sm:w-7 sm:h-7 text-white" />
                        </div>
                        <div className="flex-1 min-w-0">
                            <p className="text-xs sm:text-sm font-bold text-gray-900 truncate">
                                {user.nombre_usuario}
                            </p>
                            <p className="text-xs text-gray-500 font-medium mt-0.5 truncate">
                                {user.rol}
                            </p>
                        </div>
                    </div>
                </div>
            </div>

            {/* Navegación Principal */}
            <div className="flex-1 overflow-y-auto px-3 sm:px-4 py-4 sm:py-5">
                <div className="mb-2 sm:mb-3">
                    <p className="text-xs font-bold text-gray-400 uppercase tracking-wider px-2">
                        Navegación
                    </p>
                </div>

                <nav className="space-y-1 sm:space-y-1.5">
                    {menuPermitido.map((item) => {
                        const isActive = location.pathname === item.path;
                        const Icon = item.icon;

                        return (
                            <button
                                key={item.path}
                                onClick={() => {
                                    navigate(item.path);
                                    onClose && onClose();
                                }}
                                className={`
                                    w-full flex items-center gap-2 sm:gap-3 px-3 sm:px-4 py-2 sm:py-3 rounded-xl 
                                    transition-all duration-200 text-xs sm:text-sm font-semibold
                                    group relative overflow-hidden
                                    ${isActive 
                                        ? 'bg-gradient-to-r from-[#B91C1C] to-[#7F1D1D] text-white shadow-lg shadow-[#B91C1C]/20 scale-[1.02]' 
                                        : 'text-gray-600 hover:bg-gray-100 hover:text-[#B91C1C]'
                                    }
                                `}
                            >
                                {/* Indicador de activo */}
                                {isActive && (
                                    <div className="absolute left-0 top-1/2 -translate-y-1/2 w-1 h-6 sm:h-8 bg-[#F59E0B] rounded-r-full"></div>
                                )}

                                {/* Icono */}
                                <div className={`
                                    w-8 h-8 sm:w-9 sm:h-9 rounded-lg flex items-center justify-center flex-shrink-0
                                    transition-all duration-200
                                    ${isActive 
                                        ? 'bg-white/20' 
                                        : 'bg-gray-100 group-hover:bg-[#B91C1C]/10'
                                    }
                                `}>
                                    <Icon className={`w-4 h-4 sm:w-5 sm:h-5 ${isActive ? 'text-white' : 'text-gray-600 group-hover:text-[#B91C1C]'}`} />
                                </div>

                                {/* Texto */}
                                <span className="flex-1 text-left truncate">
                                    {item.label}
                                </span>

                                {/* Flecha */}
                                <ChevronRight className={`
                                    w-3 h-3 sm:w-4 sm:h-4 transition-all duration-200 flex-shrink-0
                                    ${isActive 
                                        ? 'text-white opacity-100' 
                                        : 'text-gray-400 opacity-0 group-hover:opacity-100 group-hover:translate-x-0.5'
                                    }
                                `} />
                            </button>
                        );
                    })}
                </nav>
            </div>

            {/* Footer */}
            <div className="px-3 sm:px-4 py-4 sm:py-5 border-t border-gray-200 space-y-3 sm:space-y-4 flex-shrink-0">
                {/* Botón de Cerrar Sesión */}
                <button
                    onClick={() => {
                        localStorage.removeItem('usuario');
                        localStorage.removeItem('token');
                        navigate('/');
                    }}
                    className="w-full flex items-center justify-center gap-2 px-3 sm:px-4 py-2 sm:py-3 
                             bg-white border-2 border-gray-200 rounded-xl 
                             text-gray-700 hover:border-[#F59E0B] hover:bg-[#F59E0B]/5 
                             hover:text-[#F59E0B] transition-all duration-200 
                             text-xs sm:text-sm font-bold group shadow-sm hover:shadow-md"
                >
                    <LogOut className="w-4 h-4 group-hover:rotate-12 transition-transform duration-200 flex-shrink-0" />
                    <span className="hidden sm:inline">Cerrar Sesión</span>
                    <span className="sm:hidden">Salir</span>
                </button>

                {/* Información del sistema */}
                <div className="text-center space-y-1">
                    <p className="text-xs text-gray-400 font-medium">
                        Versión 2.0.0
                    </p>
                    <p className="text-[10px] text-gray-400">
                        © 2026 UNIDOS
                    </p>
                </div>
            </div>
        </div>
    );
};

export default Sidebar;