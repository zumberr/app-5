import 'package:app_monedas/modelos/cambio_moneda.dart';
import 'package:app_monedas/modelos/moneda.dart';
import 'package:app_monedas/servicios/api_exception.dart';
import 'package:app_monedas/servicios/monedaservicio.dart';
import 'package:app_monedas/servicios/usuarioservicio.dart';
import 'package:flutter/material.dart';

class Inicio extends StatefulWidget {
  const Inicio({super.key});

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  final MonedaServicio _monedaServicio = MonedaServicio();
  final UsuarioServicio _usuarioServicio = UsuarioServicio();

  List<Moneda> _monedas = [];
  List<CambioMoneda> _cambios = [];
  Moneda? _monedaSeleccionada;

  DateTime _desde = DateTime(2010, 1, 1);
  DateTime _hasta = DateTime(2025, 12, 31);

  bool _cargandoMonedas = true;
  bool _consultando = false;
  String? _mensaje;

  @override
  void initState() {
    super.initState();
    _cargarMonedas();
  }

  Future<void> _cargarMonedas() async {
    try {
      final datos = await _monedaServicio.listar();
      if (!mounted) return;
      setState(() {
        _monedas = datos;
        _monedaSeleccionada = null;
        _cargandoMonedas = false;
        _mensaje = datos.isEmpty ? 'No hay monedas registradas' : null;
      });
    } on ApiException catch (error) {
      _mostrarError(error.mensaje);
    } catch (_) {
      _mostrarError('No fue posible conectar con la API');
    }
  }

  Future<void> _consultarCambios() async {
    final moneda = _monedaSeleccionada;
    if (moneda == null) {
      _mostrarSnack('Seleccione una moneda');
      return;
    }
    if (_desde.isAfter(_hasta)) {
      _mostrarSnack('La fecha desde no puede ser mayor que la fecha hasta');
      return;
    }

    setState(() {
      _consultando = true;
      _mensaje = null;
      _cambios = [];
    });

    try {
      final datos = await _monedaServicio.listarPorPeriodo(
        idMoneda: moneda.id,
        desde: _desde,
        hasta: _hasta,
      );
      if (!mounted) return;
      setState(() {
        _cambios = datos;
        _mensaje = datos.isEmpty ? 'No hay cambios en el periodo elegido' : null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _mensaje = error.mensaje;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _mensaje = 'No fue posible consultar la API';
      });
    } finally {
      if (mounted) {
        setState(() {
          _consultando = false;
        });
      }
    }
  }

  Future<void> _seleccionarFecha({required bool esDesde}) async {
    final fechaActual = esDesde ? _desde : _hasta;
    final fecha = await showDatePicker(
      context: context,
      initialDate: fechaActual,
      firstDate: DateTime(1990),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (fecha == null) return;
    setState(() {
      if (esDesde) {
        _desde = fecha;
      } else {
        _hasta = fecha;
      }
    });
  }

  Future<void> _cerrarSesion() async {
    await _usuarioServicio.cerrarSesion();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    setState(() {
      _mensaje = mensaje;
      _cargandoMonedas = false;
    });
  }

  void _mostrarSnack(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  String _formatearFecha(DateTime fecha) {
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '${fecha.year}-$mes-$dia';
  }

  String _formatearValor(double valor) {
    return valor.toStringAsFixed(4);
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Consulta de monedas'),
        backgroundColor: const Color(0xFF166534),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Cerrar sesion',
            onPressed: _cerrarSesion,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _cargandoMonedas
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _cargarMonedas,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownButtonFormField<Moneda>(
                            value: _monedaSeleccionada,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Moneda',
                              prefixIcon: Icon(Icons.payments_outlined),
                            ),
                            items: _monedas
                                .map(
                                  (moneda) => DropdownMenuItem(
                                    value: moneda,
                                    child: Text(moneda.etiqueta),
                                  ),
                                )
                                .toList(),
                            onChanged: (moneda) {
                              setState(() {
                                _monedaSeleccionada = moneda;
                                _cambios = [];
                                _mensaje = null;
                              });
                            },
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _CampoFecha(
                                  etiqueta: 'Desde',
                                  valor: _formatearFecha(_desde),
                                  onTap: () => _seleccionarFecha(esDesde: true),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _CampoFecha(
                                  etiqueta: 'Hasta',
                                  valor: _formatearFecha(_hasta),
                                  onTap: () => _seleccionarFecha(esDesde: false),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 48,
                            child: FilledButton.icon(
                              onPressed: _consultando ? null : _consultarCambios,
                              icon: _consultando
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.search),
                              label: const Text('Consultar cambios'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_mensaje != null)
                    Card(
                      elevation: 0,
                      color: const Color(0xFFEFF6FF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(_mensaje!),
                      ),
                    ),
                  if (_cambios.isNotEmpty)
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Fecha')),
                            DataColumn(label: Text('Moneda')),
                            DataColumn(label: Text('Sigla')),
                            DataColumn(label: Text('Valor')),
                          ],
                          rows: _cambios
                              .map(
                                (cambio) => DataRow(
                                  cells: [
                                    DataCell(Text(_formatearFecha(cambio.fecha))),
                                    DataCell(Text(cambio.moneda.nombre)),
                                    DataCell(Text(cambio.moneda.sigla)),
                                    DataCell(Text(_formatearValor(cambio.valor))),
                                  ],
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _CampoFecha extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final VoidCallback onTap;

  const _CampoFecha({
    required this.etiqueta,
    required this.valor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: etiqueta,
          prefixIcon: const Icon(Icons.calendar_month_outlined),
        ),
        child: Text(
          valor,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
