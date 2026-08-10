const API_BASE = '/api';
const MAX_GRABACION_MS = 60000;

const esAndroidWebView = (() => {
  const ua = navigator.userAgent || navigator.vendor || window.opera;
  const esAndroid = /android/i.test(ua);
  const esWebView = /(wv|\(0x0001)\).*Version\/[\d\.]+/.test(ua) || /Android.*(wv|WebView)/.test(ua);
  return esAndroid && esWebView;
})();

const ICONOS_CATEGORIA = {
  Alimentación: '🍔', Transporte: '🚌', Hogar: '🏠', Salud: '🏥',
  Educación: '📚', Entretenimiento: '🎬', Tecnología: '📱',
  Compras: '🛍️', Servicios: '💡', Viajes: '✈️', Otros: '❓',
};

const estadoApp = {
  pantallaActual: 'inicio',
  grabando: false,
  procesando: false,
  gastoDetectado: null,
  gastoEditando: null,
  mediaRecorder: null,
  stream: null,
  intervaloTiempo: null,
  tiempoGrabacion: 0,
  categorias: [],
  metodosPago: [],
  gastos: [],
  filtros: { categoria: '', metodo_pago: '', buscar: '', fecha_desde: '', fecha_hasta: '' },
  paginacion: { pagina: 1, limite: 50, total: 0, total_paginas: 0 },
};

const elementos = {};

function $(id) { return document.getElementById(id); }

function formatearMoneda(valor) {
  if (valor === null || valor === undefined || isNaN(valor)) return '$0';
  return '$' + Math.round(valor).toLocaleString('es-CO');
}

function formatearFecha(valor) {
  if (!valor) return '';
  const partes = valor.split('-');
  if (partes.length !== 3) return valor;
  return partes[2] + '/' + partes[1] + '/' + partes[0];
}

function formatearFechaISO(fechaInput) {
  return fechaInput || new Date().toISOString().slice(0, 10);
}

function fechaColombianaHoy() {
  const ahora = new Date();
  const anio = ahora.getFullYear();
  const mes = String(ahora.getMonth() + 1).padStart(2, '0');
  const dia = String(ahora.getDate()).padStart(2, '0');
  return `${anio}-${mes}-${dia}`;
}

function mostrarToast(mensaje, esError = false) {
  const toast = $('toast');
  const span = $('toast-mensaje');
  if (!toast || !span) return;
  span.textContent = mensaje;
  if (esError) { toast.classList.add('bg-red-600'); toast.classList.remove('bg-gray-700'); }
  else { toast.classList.add('bg-gray-700'); toast.classList.remove('bg-red-600'); }
  toast.classList.remove('hidden');
  clearTimeout(window._toastTimeout);
  window._toastTimeout = setTimeout(() => {
    toast.classList.add('hidden');
  }, 3000);
}

function cambiarPantalla(pantalla) {
  const screens = ['inicio', 'confirmar', 'editar', 'historial', 'estadisticas', 'mensaje'];
  screens.forEach(s => {
    const el = $(`screen-${s}`);
    if (el) el.classList.toggle('screen-hidden', s !== pantalla);
  });
  estadoApp.pantallaActual = pantalla;
  const navItems = document.querySelectorAll('.nav-item');
  navItems.forEach(item => item.classList.remove('active'));
  const navMap = { inicio: 'nav-inicio', historial: 'nav-historial', estadisticas: 'nav-estadisticas' };
  const navId = navMap[pantalla];
  if (navId) {
    const navEl = $(navId);
    if (navEl) navEl.classList.add('active');
  }
  const btnGrabar = $('btn-grabar');
  if (btnGrabar) btnGrabar.classList.remove('grabando', 'procesando');
  const iconoGrabar = $('icon-grabar');
  if (iconoGrabar) iconoGrabar.textContent = '🎙️';
  const estadoGrabacion = $('estado-grabacion');
  if (estadoGrabacion) estadoGrabacion.style.display = 'block';
  const contadorTiempo = $('contador-tiempo');
  if (contadorTiempo) contadorTiempo.classList.add('hidden');
}

async function cargarDatosIniciales() {
  try {
    const [catRes, metodoRes, gastosRes, statsRes] = await Promise.all([
      fetch(`${API_BASE}/categorias`).then(r => r.json()),
      fetch(`${API_BASE}/metodos-pago`).then(r => r.json()),
      fetch(`${API_BASE}/gastos`).then(r => r.json()),
      fetch(`${API_BASE}/estadisticas`).then(r => r.json()),
    ]);

    if (catRes.ok) estadoApp.categorias = catRes.data;
    if (metodoRes.ok) estadoApp.metodosPago = metodoRes.data;

    if (gastosRes.ok) {
      estadoApp.gastos = gastosRes.data.gastos;
      estadoApp.paginacion = gastosRes.data.paginacion;
      renderizarUltimosGastos(gastosRes.data.gastos.slice(0, 3));
    }

    if (statsRes.ok) {
      const total = statsRes.data.total_mes;
      const el = $('total-mes-display');
      if (el) el.textContent = formatearMoneda(total);
    }

    poblarSelects();
  } catch (error) {
    console.error('[cargarDatosIniciales]', error);
    mostrarToast('No pudimos cargar los datos. Revisa tu conexión.', true);
  }
}

function poblarSelects() {
  const catEdit = $('edit-categoria');
  const catFiltro = $('filtro-categoria');
  const metodoEdit = $('edit-metodo-pago');
  const metodoFiltro = $('filtro-metodo-pago');

  [catEdit, catFiltro].forEach(el => {
    if (el) {
      el.innerHTML = '<option value="">Seleccionar...</option>';
      estadoApp.categorias.forEach(cat => {
        const option = document.createElement('option');
        option.value = cat;
        option.textContent = cat;
        el.appendChild(option);
      });
    }
  });

  [metodoEdit, metodoFiltro].forEach(el => {
    if (el) {
      el.innerHTML = '<option value="">Seleccionar...</option>';
      estadoApp.metodosPago.forEach(met => {
        const option = document.createElement('option');
        option.value = met;
        option.textContent = met;
        el.appendChild(option);
      });
    }
  });
}

function iniciarContador() {
  estadoApp.tiempoGrabacion = 0;
  const contador = $('contador-tiempo');
  if (contador) {
    contador.textContent = '00:00';
    contador.classList.remove('hidden');
  }
  const estadoTexto = $('texto-estado');
  if (estadoTexto) estadoTexto.textContent = 'Escuchando...';
  estadoApp.intervaloTiempo = setInterval(() => {
    estadoApp.tiempoGrabacion++;
    const minutos = String(Math.floor(estadoApp.tiempoGrabacion / 60)).padStart(2, '0');
    const segundos = String(estadoApp.tiempoGrabacion % 60).padStart(2, '0');
    if (contador) contador.textContent = `${minutos}:${segundos}`;

    if (estadoApp.tiempoGrabacion >= MAX_GRABACION_MS / 1000) {
      detenerGrabacion();
    }
  }, 1000);
}

function detenerContador() {
  if (estadoApp.intervaloTiempo) {
    clearInterval(estadoApp.intervaloTiempo);
    estadoApp.intervaloTiempo = null;
  }
  const contador = $('contador-tiempo');
  if (contador) contador.classList.add('hidden');
  const estadoTexto = $('texto-estado');
  if (estadoTexto) estadoTexto.textContent = 'Procesando...';
}

async function solicitarPermisoMicrofono() {
  if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
    return { concedido: false, error: 'Tu navegador no soporta grabación de audio.' };
  }

  try {
    const streamTemporal = await navigator.mediaDevices.getUserMedia({
      audio: {
        echoCancellation: true,
        noiseSuppression: true,
        autoGainControl: true,
        sampleRate: 48000,
      },
    });

    streamTemporal.getTracks().forEach(track => track.stop());
    return { concedido: true };
  } catch (error) {
    if (esAndroidWebView) {
      return {
        concedido: false,
        error: 'Necesitas otorgar permiso de micrófono en Ajustes > Aplicaciones > GastoVoz > Permisos',
      };
    }
    return {
      concedido: false,
      error: 'Necesitamos permiso para acceder al micrófono. Actívalo y recarga la página.',
    };
  }
}

async function iniciarGrabacion(e) {
  e.preventDefault();
  e.stopPropagation();

  if (estadoApp.procesando) return;

  const btnGrabar = $('btn-grabar');
  const iconoGrabar = $('icon-grabar');
  if (!btnGrabar || !iconoGrabar) return;

  const permiso = await solicitarPermisoMicrofono();
  if (!permiso.concedido) {
    mostrarToast(permiso.error, true);
    return;
  }

  try {
    estadoApp.stream = await navigator.mediaDevices.getUserMedia({
      audio: {
        echoCancellation: true,
        noiseSuppression: true,
        autoGainControl: true,
        sampleRate: 48000,
      },
    });
  } catch (error) {
    console.error('[iniciarGrabacion]', error);
    mostrarToast(permiso.error, true);
    return;
  }

  const opciones = { mimeType: 'audio/webm;codecs=opus' };
  if (!MediaRecorder.isTypeSupported(opciones.mimeType)) {
    if (MediaRecorder.isTypeSupported('audio/webm')) {
      opciones.mimeType = 'audio/webm';
    } else {
      opciones.mimeType = '';
    }
  }

  try {
    estadoApp.mediaRecorder = new MediaRecorder(estadoApp.stream, opciones);
  } catch (error) {
    console.error('[iniciarGrabacion]', error);
    mostrarToast('No se pudo iniciar la grabación. Intenta con otro navegador.', true);
    return;
  }

  const fragments = [];
  estadoApp.mediaRecorder.ondataavailable = (event) => {
    if (event.data && event.data.size > 0) {
      fragments.push(event.data);
    }
  };

  estadoApp.mediaRecorder.onstop = async () => {
    const blob = new Blob(fragments, { type: 'audio/webm' });
    if (blob.size === 0) {
      mostrarToast('La grabación está vacía. Intenta nuevamente.', true);
      estadoApp.grabando = false;
      return;
    }

    estadoApp.procesando = true;
    btnGrabar.classList.remove('grabando');
    btnGrabar.classList.add('procesando');
    iconoGrabar.textContent = '⏳';

    await procesarAudio(blob);
  };

  estadoApp.mediaRecorder.start();
  estadoApp.grabando = true;
  btnGrabar.classList.add('grabando');
  iconoGrabar.textContent = '🔴';
  iniciarContador();
}

async function detenerGrabacion() {
  if (estadoApp.mediaRecorder && estadoApp.grabando) {
    estadoApp.mediaRecorder.stop();
    estadoApp.grabando = false;
  }

  if (estadoApp.intervaloTiempo) {
    detenerContador();
  }

  if (estadoApp.stream) {
    estadoApp.stream.getTracks().forEach(track => track.stop());
    estadoApp.stream = null;
  }
}

async function procesarAudio(blob) {
  const formData = new FormData();
  formData.append('audio', blob, 'grabacion.webm');

    const controlador = new AbortController();
    const timeout = setTimeout(() => controlador.abort(), 60000);

    try {
      const res = await fetch(`${API_BASE}/gasto-voz`, {
        method: 'POST',
        body: formData,
        signal: controlador.signal,
      });

      const resultado = await res.json();

      if (!resultado.ok || !resultado.data) {
        const errorMsg = resultado.error || 'No pudimos procesar el audio. Intenta nuevamente.';
        mostrarToast(errorMsg, true);
        volverAInicio();
        return;
      }

      estadoApp.gastoDetectado = resultado.data;
      renderizarGastoDetectado(resultado.data);
      cambiarPantalla('confirmar');
    } catch (error) {
      console.error('[procesarAudio]', error);
      if (error.name === 'AbortError') {
        mostrarToast('La grabación tardó demasiado. Intenta con una frase más corta.', true);
      } else {
        mostrarToast('Error de conexión. Verifica tu red e intenta nuevamente.', true);
      }
       volverAInicio();
     } finally {
       clearTimeout(timeout);
       estadoApp.procesando = false;
     }
   }

function volverAInicio() {
  const btnGrabar = $('btn-grabar');
  const iconoGrabar = $('icon-grabar');
  if (btnGrabar) btnGrabar.classList.remove('procesando');
  if (iconoGrabar) iconoGrabar.textContent = '🎙️';
  cambiarPantalla('inicio');
}

function renderizarGastoDetectado(gasto) {
  if ($('gasto-monto')) $('gasto-monto').textContent = formatearMoneda(gasto.monto);
  if ($('gasto-categoria')) $('gasto-categoria').textContent = gasto.categoria;
  if ($('gasto-icono-categoria')) $('gasto-icono-categoria').textContent = ICONOS_CATEGORIA[gasto.categoria] || '❓';
  if ($('gasto-metodo')) $('gasto-metodo').textContent = gasto.metodo_pago;
  if ($('gasto-descripcion')) $('gasto-descripcion').textContent = gasto.descripcion;
  if ($('gasto-fecha')) $('gasto-fecha').textContent = formatearFecha(gasto.fecha);
}

function cargarFormularioEdicion(gasto) {
  if ($('edit-monto')) $('edit-monto').value = gasto.monto;
  if ($('edit-categoria')) $('edit-categoria').value = gasto.categoria;
  if ($('edit-metodo-pago')) $('edit-metodo-pago').value = gasto.metodo_pago;
  if ($('edit-descripcion')) $('edit-descripcion').value = gasto.descripcion;
  if ($('edit-fecha')) $('edit-fecha').value = gasto.fecha;
}

async function confirmarGasto() {
  if (!estadoApp.gastoDetectado) return;

  const gastoParaGuardar = {
    monto: estadoApp.gastoDetectado.monto,
    categoria: estadoApp.gastoDetectado.categoria,
    metodo_pago: estadoApp.gastoDetectado.metodo_pago,
    descripcion: estadoApp.gastoDetectado.descripcion,
    fecha: estadoApp.gastoDetectado.fecha,
  };

  try {
    const res = await fetch(`${API_BASE}/gastos`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(gastoParaGuardar),
    });

    const resultado = await res.json();

    if (resultado.ok) {
      mostrarToast('Gasto guardado correctamente');
      estadoApp.gastoDetectado = null;
      cargarDatosIniciales();
      cambiarPantalla('inicio');
    } else {
      mostrarToast(resultado.error || 'No se pudo guardar el gasto.', true);
    }
  } catch (error) {
    console.error('[confirmarGasto]', error);
    mostrarToast('Error de conexión. Intenta nuevamente.', true);
  }
}

async function guardarEdicion() {
  const gasto = estadoApp.gastoEditando || estadoApp.gastoDetectado;
  if (!gasto) return;

  const gastoActualizado = {
    monto: parseInt($('edit-monto').value, 10) || gasto.monto,
    categoria: $('edit-categoria').value || gasto.categoria,
    metodo_pago: $('edit-metodo-pago').value || gasto.metodo_pago,
    descripcion: $('edit-descripcion').value.trim() || gasto.descripcion,
    fecha: $('edit-fecha').value || fechaColombianaHoy(),
  };

  try {
    let res;
    if (estadoApp.gastoEditando && estadoApp.gastoEditando.id) {
      res = await fetch(`${API_BASE}/gastos/${estadoApp.gastoEditando.id}`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(gastoActualizado),
      });
    } else {
      res = await fetch(`${API_BASE}/gastos`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(gastoActualizado),
      });
    }

    const resultado = await res.json();

    if (resultado.ok) {
      mostrarToast('Gasto guardado correctamente');
      estadoApp.gastoDetectado = null;
      estadoApp.gastoEditando = null;
      cargarDatosIniciales();
      cambiarPantalla('inicio');
    } else {
      mostrarToast(resultado.error || 'Error al guardar el gasto.', true);
    }
  } catch (error) {
    console.error('[guardarEdicion]', error);
    mostrarToast('Error de conexión. Intenta nuevamente.', true);
  }
}

async function fetchGastos(pagina = 1) {
  const filtros = estadoApp.filtros;
  const params = new URLSearchParams({
    pagina: String(pagina),
    limite: String(estadoApp.paginacion.limite),
  });

  if (filtros.categoria) params.append('categoria', filtros.categoria);
  if (filtros.metodo_pago) params.append('metodo_pago', filtros.metodo_pago);
  if (filtros.fecha_desde) params.append('fecha_desde', filtros.fecha_desde);
  if (filtros.fecha_hasta) params.append('fecha_hasta', filtros.fecha_hasta);
  if (filtros.buscar) params.append('buscar', filtros.buscar);

  try {
    const res = await fetch(`${API_BASE}/gastos?${params.toString()}`);
    const resultado = await res.json();

    if (resultado.ok) {
      estadoApp.gastos = resultado.data.gastos;
      estadoApp.paginacion = resultado.data.paginacion;
      renderizarListaGastos(resultado.data.gastos);
    } else {
      mostrarToast('No se pudieron cargar los gastos.', true);
    }
  } catch (error) {
    console.error('[fetchGastos]', error);
    mostrarToast('Error de conexión.', true);
  }
}

function aplicarFiltros() {
  estadoApp.filtros.buscar = $('buscar-gasto')?.value.trim() || '';
  estadoApp.filtros.categoria = $('filtro-categoria')?.value || '';
  estadoApp.filtros.metodo_pago = $('filtro-metodo-pago')?.value || '';
  estadoApp.filtros.fecha_desde = $('filtro-fecha-desde')?.value || '';
  estadoApp.filtros.fecha_hasta = $('filtro-fecha-hasta')?.value || '';
  estadoApp.paginacion.pagina = 1;
  fetchGastos(1);
}

async function fetchEstadisticas() {
  try {
    const res = await fetch(`${API_BASE}/estadisticas`);
    const resultado = await res.json();

    if (resultado.ok) {
      renderizarEstadisticas(resultado.data);
    } else {
      mostrarToast('No se pudieron cargar las estadísticas.', true);
    }
  } catch (error) {
    console.error('[fetchEstadisticas]', error);
    mostrarToast('Error de conexión.', true);
  }
}

function renderizarEstadisticas(stats) {
  if ($('stats-total')) $('stats-total').textContent = formatearMoneda(stats.total_mes);
  if ($('stats-total-gastos')) $('stats-total-gastos').textContent = stats.total_gastos;

  if ($('stats-cat-nombre')) $('stats-cat-nombre').textContent = stats.categoria_principal || 'N/A';
  if ($('stats-cat-monto')) $('stats-cat-monto').textContent = formatearMoneda(stats.monto_categoria_principal);
  if ($('stats-icono-cat')) $('stats-icono-cat').textContent = ICONOS_CATEGORIA[stats.categoria_principal] || '📊';

  const contenedor = $('stats-por-categoria');
  if (contenedor) {
    contenedor.innerHTML = '';
    const categoriasOrdenadas = Object.entries(stats.gastos_por_categoria)
      .sort(([, a], [, b]) => b - a);

    if (categoriasOrdenadas.length === 0) {
      contenedor.innerHTML = '<p class="text-sm text-text-tertiary">No hay gastos este mes</p>';
      return;
    }

    const max = categoriasOrdenadas[0][1];

    categoriasOrdenadas.forEach(([categoria, monto]) => {
      const porcentaje = max > 0 ? (monto / max) * 100 : 0;
      const div = document.createElement('div');
      div.className = 'space-y-1';
      div.innerHTML = `
        <div class="flex justify-between text-sm">
          <span>${ICONOS_CATEGORIA[categoria] || '❓'} ${categoria}</span>
          <span>${formatearMoneda(monto)}</span>
        </div>
        <div class="h-2 bg-border-color rounded overflow-hidden">
          <div class="h-full bg-primary rounded transition-all" style="width: ${porcentaje}%"></div>
        </div>
      `;
      contenedor.appendChild(div);
    });
  }
}

function renderizarListaGastos(gastos) {
  const contenedor = $('lista-gastos');
  if (!contenedor) return;

  if (gastos.length === 0) {
    contenedor.innerHTML = '<p class="text-center text-text-tertiary py-8">No hay gastos registrados</p>';
    return;
  }

  contenedor.innerHTML = gastos.map(gasto => `
    <div class="gasto-item rounded-xl p-4 flex items-center justify-between" data-id="${gasto.id}">
      <div class="flex items-center gap-3">
        <span class="text-2xl">${ICONOS_CATEGORIA[gasto.categoria] || '❓'}</span>
        <div>
          <p class="font-semibold">${gasto.descripcion}</p>
          <p class="text-sm text-text-secondary">${gasto.categoria} · ${formatearFecha(gasto.fecha)}</p>
        </div>
      </div>
      <div class="text-right">
        <p class="font-bold">${formatearMoneda(gasto.monto)}</p>
        <p class="text-xs text-text-tertiary">${gasto.metodo_pago}</p>
        <button data-id="${gasto.id}" class="btn-eliminar text-red-400 text-xs mt-1" type="button">Eliminar</button>
      </div>
    </div>
  `);

  document.querySelectorAll('.btn-eliminar').forEach(btn => {
    btn.addEventListener('click', (e) => {
      const id = e.currentTarget.getAttribute('data-id');
      eliminarGasto(id);
    });
  });

  document.querySelectorAll('[data-id]').forEach(item => {
    item.addEventListener('click', () => {
      const id = parseInt(item.getAttribute('data-id'), 10);
      cargarGastoParaEditar(id);
    });
  });
}

function renderizarUltimosGastos(gastos) {
  const contenedor = $('ultimos-gastos-preview');
  if (!contenedor) return;

  if (gastos.length === 0) {
    contenedor.innerHTML = '<p class="text-center text-text-tertiary text-sm">Aún no tienes gastos registrados</p>';
    return;
  }

  contenedor.innerHTML = `
    <div class="flex justify-between text-sm mb-2">
      <span class="text-text-secondary">Últimos gastos</span>
      <button id="btn-ver-historial" type="button" class="text-primary font-medium">Ver todos →</button>
    </div>
    ${gastos.map(gasto => `
      <div class="flex justify-between items-center py-2 border-b border-border-color">
        <span class="text-sm text-text-secondary">${gasto.descripcion} · ${gasto.categoria}</span>
        <span class="font-medium">${formatearMoneda(gasto.monto)}</span>
      </div>
    `).join('')}
  `;

  const btnVerHistorial = $('btn-ver-historial');
  if (btnVerHistorial) {
    btnVerHistorial.addEventListener('click', () => cambiarPantalla('historial'));
  }
}

async function cargarGastoParaEditar(id) {
  try {
    const res = await fetch(`${API_BASE}/gastos/${id}`);
    const resultado = await res.json();
    if (resultado.ok) {
      estadoApp.gastoEditando = resultado.data;
      cargarFormularioEdicion(resultado.data);
      estadoApp.gastoDetectado = null;
      cambiarPantalla('editar');
    } else {
      mostrarToast('No se encontró el gasto.', true);
    }
  } catch (error) {
    console.error('[cargarGastoParaEditar]', error);
    mostrarToast('Error de conexión.', true);
  }
}

async function eliminarGasto(id) {
  if (!confirm('¿Estás seguro de eliminar este gasto?')) return;

  try {
    const res = await fetch(`${API_BASE}/gastos/${id}`, { method: 'DELETE' });
    const resultado = await res.json();
    if (resultado.ok) {
      mostrarToast('Gasto eliminado');
      if (estadoApp.pantallaActual === 'historial') {
        fetchGastos(estadoApp.paginacion.pagina);
      } else {
        cargarDatosIniciales();
      }
    } else {
      mostrarToast(resultado.error || 'Error al eliminar.', true);
    }
  } catch (error) {
    console.error('[eliminarGasto]', error);
    mostrarToast('Error de conexión.', true);
  }
}

function initEventListeners() {
  const btnGrabar = $('btn-grabar');
  if (btnGrabar) {
    btnGrabar.addEventListener('mousedown', iniciarGrabacion);
    btnGrabar.addEventListener('mouseup', detenerGrabacion);
    btnGrabar.addEventListener('mouseleave', () => {
      if (estadoApp.grabando) detenerGrabacion();
    });
    btnGrabar.addEventListener('touchstart', (e) => {
      e.preventDefault();
      iniciarGrabacion(e);
    });
    btnGrabar.addEventListener('touchend', (e) => {
      e.preventDefault();
      detenerGrabacion();
    });
  }

  $('btn-confirmar')?.addEventListener('click', confirmarGasto);
  $('btn-editar')?.addEventListener('click', () => {
    if (estadoApp.gastoDetectado) {
      estadoApp.gastoEditando = null;
      cargarFormularioEdicion(estadoApp.gastoDetectado);
      cambiarPantalla('editar');
    }
  });
  $('btn-guardar-editado')?.addEventListener('click', guardarEdicion);
  $('btn-cancelar-editar')?.addEventListener('click', volverAInicio);

  $('btn-cerrar-mensaje')?.addEventListener('click', volverAInicio);

  $('buscar-gasto')?.addEventListener('input', () => {
    clearTimeout(window._busquedaTimeout);
    window._busquedaTimeout = setTimeout(aplicarFiltros, 500);
  });

  $('filtro-categoria')?.addEventListener('change', aplicarFiltros);
  $('filtro-metodo-pago')?.addEventListener('change', aplicarFiltros);
  $('btn-aplicar-filtros')?.addEventListener('click', aplicarFiltros);

  $('nav-inicio')?.addEventListener('click', () => {
    if (estadoApp.gastoDetectado || estadoApp.gastoEditando) {
      estadoApp.gastoDetectado = null;
      estadoApp.gastoEditando = null;
    }
    cambiarPantalla('inicio');
  });
  $('nav-historial')?.addEventListener('click', () => {
    cambiarPantalla('historial');
    fetchGastos(1);
  });
  $('nav-estadisticas')?.addEventListener('click', () => {
    cambiarPantalla('estadisticas');
    fetchEstadisticas();
  });
  $('btn-refrescar')?.addEventListener('click', () => fetchGastos(estadoApp.paginacion.pagina));
}

function toggleBarraProgreso(mostrar) {
  let barra = document.getElementById('barra-progreso');
  if (mostrar) {
    if (!barra) {
      barra = document.createElement('div');
      barra.id = 'barra-progreso';
      barra.className = 'barra-progreso';
      document.body.prepend(barra);
    }
    barra.style.display = 'block';
  } else if (barra) {
    barra.style.display = 'none';
  }
}

document.addEventListener('DOMContentLoaded', () => {
  initEventListeners();
  cargarDatosIniciales();
  cambiarPantalla('inicio');
});
