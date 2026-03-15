import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { Eye, EyeOff, BarChart3, User, LockKeyhole, Shield, LogIn } from 'lucide-react';

const fotos = ['/Foto1.png', '/Foto2.png', '/Foto3.png'];

const Login = () => {
  const navigate = useNavigate();
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [fotoActual, setFotoActual] = useState(0);

  const [formData, setFormData] = useState({
    nombre_usuario: '',
    contrasena: '',
  });

  // Rotacion automatica de fotos cada 4 segundos
  useEffect(() => {
    const interval = setInterval(() => {
      setFotoActual((prev) => (prev + 1) % fotos.length);
    }, 4000);
    return () => clearInterval(interval);
  }, []);

  const handleLogin = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      const API_URL = import.meta.env.VITE_API_URL;

      const response = await fetch(`${API_URL}/auth/login`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          nombre_usuario: formData.nombre_usuario,
          contrasena: formData.contrasena
        })
      });

      const data = await response.json();

      if (!response.ok) {
        throw new Error(data.message || 'Error al iniciar sesión');
      }

      if (data.success) {
        localStorage.setItem('token', data.data.token);
        localStorage.setItem('usuario', JSON.stringify(data.data.usuario));
        navigate('/dashboard');
      } else {
        throw new Error(data.message || 'Error al iniciar sesión');
      }

    } catch (err) {
      setError(err.message || 'Error al iniciar sesión');
    } finally {
      setLoading(false);
    }
  };

  const irAResultados = () => {
    navigate('/resultados-en-vivo');
  };

  const inputClasses =
    "w-full pl-10 pr-4 py-3 rounded-xl text-gray-800 bg-white border border-gray-200 focus:border-[#F59E0B] focus:ring-4 focus:ring-[#F59E0B]/20 outline-none transition-all duration-300 font-medium placeholder:text-gray-400 shadow-sm text-sm";

  const labelClasses =
    "text-white text-xs font-bold uppercase tracking-wider ml-1 mb-1.5 block";

  return (
    <div className="flex flex-col md:flex-row h-screen w-full font-sans overflow-hidden">
      {/* PANEL IZQUIERDO - FORMULARIO */}
      <div className="w-full md:w-[480px] lg:w-[520px] bg-gradient-to-br from-[#450A0A] via-[#450A0A] to-[#F59E0B] flex flex-col relative shadow-2xl z-20 h-auto md:h-full overflow-y-auto">
        <div className="min-h-screen md:min-h-full flex flex-col justify-center p-4 sm:p-8 md:p-10 bg-black/20 backdrop-blur-sm">
          {/* Logo */}
          <div className="flex flex-col items-center mb-6 sm:mb-8">
            <div className="mb-3 sm:mb-5 transform hover:scale-105 transition-transform bg-white/10 p-3 sm:p-4 rounded-2xl backdrop-blur-md">
              <img src="/Logo.png" alt="UNIDOS" className="h-20 sm:h-24 w-auto object-contain" />
            </div>
          
          </div>

          {/* Formulario */}
          <form onSubmit={handleLogin} className="w-full space-y-4 sm:space-y-5">
            {/* Usuario */}
            <div>
              <label className={labelClasses}>Usuario</label>
              <div className="relative group">
                <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none text-gray-400 group-focus-within:text-[#F59E0B]">
                  <User size={18} strokeWidth={2} />
                </div>
                <input
                  type="text"
                  placeholder="Ingresa tu usuario"
                  className={inputClasses}
                  value={formData.nombre_usuario}
                  onChange={(e) => setFormData({ ...formData, nombre_usuario: e.target.value })}
                  required
                />
              </div>
            </div>

            {/* Contraseña */}
            <div>
              <label className={labelClasses}>Contraseña</label>
              <div className="relative group">
                <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none text-gray-400 group-focus-within:text-[#F59E0B]">
                  <LockKeyhole size={18} strokeWidth={2} />
                </div>
                <input
                  type={showPassword ? 'text' : 'password'}
                  placeholder="••••••••"
                  className={`${inputClasses} pr-12`}
                  value={formData.contrasena}
                  onChange={(e) => setFormData({ ...formData, contrasena: e.target.value })}
                  required
                />
                <button
                  type="button"
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-[#F59E0B] p-1 rounded-md transition-colors"
                  onClick={() => setShowPassword(!showPassword)}
                >
                  {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                </button>
              </div>
            </div>

            {/* Mensaje de error */}
            {error && (
              <div className="bg-red-500/20 border border-red-500/50 text-white text-xs sm:text-sm p-3 rounded-xl flex items-center gap-2 backdrop-blur-sm">
                <Shield size={16} className="text-red-300 flex-shrink-0" />
                <span>{error}</span>
              </div>
            )}

            {/* Botón Login */}
            <div className="pt-2 sm:pt-4">
              <button
                type="submit"
                disabled={loading}
                className={`w-full bg-[#F59E0B] text-white font-bold py-3 sm:py-3.5 rounded-xl hover:bg-[#e68906] hover:shadow-xl transition-all shadow-lg transform hover:-translate-y-0.5 flex items-center justify-center gap-2 text-sm sm:text-base ${loading ? 'opacity-70 cursor-not-allowed' : ''
                  }`}
              >
                {loading ? (
                  <>
                    <div className="w-5 h-5 border-2 border-white border-t-transparent rounded-full animate-spin"></div>
                    <span className="hidden sm:inline">Ingresando...</span>
                    <span className="sm:hidden">Entrando...</span>
                  </>
                ) : (
                  <>
                    <LogIn size={18} />
                    <span>Iniciar Sesión</span>
                  </>
                )}
              </button>
            </div>
          </form>

          {/* Acceso Público */}
          <div className="mt-6 sm:mt-10">
            <div className="relative flex items-center py-3">
              <div className="flex-grow border-t border-white/20"></div>
              <span className="flex-shrink mx-3 text-white/60 text-xs font-medium uppercase tracking-wider">
                Acceso Público
              </span>
              <div className="flex-grow border-t border-white/20"></div>
            </div>
            <button
              onClick={irAResultados}
              className="w-full group flex items-center justify-center gap-2 px-4 py-3 bg-white/10 hover:bg-white/20 border border-white/20 rounded-xl text-white transition-all backdrop-blur-sm text-sm"
            >
              <BarChart3 size={18} className="text-[#F59E0B] group-hover:scale-110 transition-transform flex-shrink-0" />
              <span className="font-medium">Ver Resultados en Vivo</span>
            </button>
          </div>

          {/* Footer */}
          
        </div>
      </div>

      {/* PANEL DERECHO - CARRUSEL DE FOTOS */}
      <div className="hidden md:flex flex-1 relative h-full overflow-hidden bg-[#7F1D1D]">
        {/* Fotos con transicion */}
        {fotos.map((foto, index) => (
          <div
            key={foto}
            className="absolute inset-0 transition-opacity duration-1000 ease-in-out"
            style={{ opacity: fotoActual === index ? 1 : 0 }}
          >
            <img
              src={foto}
              alt={`Foto campaña ${index + 1}`}
              className="w-full h-full object-cover"
            />
            {/* Overlay oscuro para legibilidad */}
            <div className="absolute inset-0 bg-gradient-to-t from-[#450A0A]/80 via-transparent to-[#450A0A]/40"></div>
          </div>
        ))}

        {/* Indicadores de foto */}
        <div className="absolute bottom-28 left-1/2 -translate-x-1/2 z-20 flex gap-2">
          {fotos.map((_, index) => (
            <button
              key={index}
              onClick={() => setFotoActual(index)}
              className={`h-2 rounded-full transition-all duration-300 ${
                fotoActual === index
                  ? 'w-8 bg-[#F59E0B]'
                  : 'w-2 bg-white/50 hover:bg-white/80'
              }`}
            />
          ))}
        </div>

        {/* Logo y texto superpuesto en la parte inferior */}
        <div className="absolute bottom-6 left-0 right-0 z-10 px-10">
         
        </div>
      </div>
    </div>
  );
};

export default Login;
