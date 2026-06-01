import 'package:drinks_mobile_app/domain/db_helper_users.dart';
import 'package:drinks_mobile_app/domain/navigation_drawer.dart';
import 'package:drinks_mobile_app/presentation/providers/users_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PropertyUser {
  const PropertyUser({
    required this.title,
    required this.icon,
    required this.isEdit,
    required this.value,
    required this.onEditSaved,
    this.blur = false,
  });

  final String title;
  final IconData icon;
  final bool isEdit;
  final String value;
  final UserData Function(UserData state, String newValue) onEditSaved;
  final bool blur;
}

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final userNotifier = ref.watch(appUserProvider);
    final List<PropertyUser> userData = _loadUserData(userNotifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text("User profile"),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20.0),
          child: IconButton(
            onPressed: () => MainContainerScreen.openDrawer(),
            icon: Icon(Icons.menu),
            iconSize: 35,
            highlightColor: Colors.grey[300],
          ),
        ),
      ),
      body: _ProfileBody(
        userInfo: userData,
        pictureUrl: (userNotifier.pictureUrl.isNotEmpty
            ? userNotifier.pictureUrl
            : null),
      ),
    );
  }

  List<PropertyUser> _loadUserData(UserData data) {
    return [
      PropertyUser(
        title: 'Username',
        icon: Icons.person,
        isEdit: true,
        value: data.username,
        onEditSaved: (state, newValue) {
          return state.copyWith(username: newValue);
        },
      ),
      PropertyUser(
        title: 'Email',
        icon: Icons.email,
        isEdit: false,
        value: data.email,
        onEditSaved: (state, newValue) {
          return state.copyWith(email: newValue);
        },
      ),
      PropertyUser(
        title: 'Password',
        icon: Icons.lock,
        isEdit: true,
        value: data.psw,
        blur: true,
        onEditSaved: (state, newValue) {
          return state.copyWith(psw: newValue);
        },
      ),
    ];
  }
}

class _ProfileBody extends StatelessWidget {
  final List<PropertyUser> userInfo;
  final String? pictureUrl;

  const _ProfileBody({required this.userInfo, this.pictureUrl});

  @override
  Widget build(BuildContext context) {
    // 1. Calculamos la mitad del ancho de la pantalla para que sea responsivo
    final double pictureSize = MediaQuery.of(context).size.width * 0.5;

    // 2. Extraemos la URL de manera segura
    final String? urlImagen = pictureUrl;

    return Center(
      child: Column(
        children: [
          Container(
            width: pictureSize,
            height: pictureSize,
            // Definimos el contenedor como un círculo con un borde grueso
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors
                  .grey[300], // Fondo por defecto mientras carga o si falla
              border: Border.all(
                color: Colors
                    .indigo, // Color del borde grueso para diferenciar del fondo
                width: 5.0, // Grosor del borde
              ),
            ),
            // Forzamos a que el contenido interior se recorte de forma circular
            clipBehavior: Clip.antiAlias,
            child: _construirContenido(urlImagen, pictureSize),
          ),
          SizedBox(height: 10),

          Expanded(child: _userData(propertys: userInfo)),
        ],
      ),
    );
  }

  Widget _construirContenido(String? url, double tamano) {
    // CASO 1: Si el string de la URL es nulo o está vacío, mostramos el signo de pregunta
    if (url == null || url.trim().isEmpty) {
      return _onNoProfilePicture(tamano);
    }

    // CASO 2: Intentamos cargar la imagen de la red
    return Image.network(
      url,
      fit: BoxFit.cover, // Llena el círculo sin deformar la imagen
      width: tamano,
      height: tamano,
      // En caso de que la URL exista pero falle la descarga (404, sin internet, etc.)
      errorBuilder: (context, error, stackTrace) {
        return _onNoProfilePicture(tamano);
      },
      // Mientras la imagen se está descargando de la red
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: SizedBox(
            width: tamano * 0.25, // Progreso proporcional al tamaño del avatar
            height: tamano * 0.25,
            child: const CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo),
            ),
          ),
        );
      },
    );
  }

  // Widget reutilizable para el estado sin imagen / error
  Widget _onNoProfilePicture(double tamano) {
    return Container(
      color: Colors.grey[200], // Color de fondo interno del placeholder
      child: Icon(
        Icons.help_outline, // Icono de signo de pregunta
        size:
            tamano *
            0.4, // El icono escala proporcionalmente (40% del tamaño total)
        color: Colors.grey[600],
      ),
    );
  }
}

class _userData extends StatelessWidget {
  final List<PropertyUser> propertys;
  const _userData({required this.propertys});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: propertys.length,
      itemBuilder: (context, index) => _itemProperty(prop: propertys[index]),
    );
  }
}

class _itemProperty extends ConsumerWidget {
  final PropertyUser prop;

  const _itemProperty({super.key, required this.prop});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var textStyle = Theme.of(context).textTheme;
    TextEditingController textController = TextEditingController();

    return Card(
      child: ListTile(
        minTileHeight: 80,
        title: Text(prop.title, style: textStyle.titleLarge),
        subtitle: prop.blur ? Text("*********") : Text(prop.value),
        leading: Icon(prop.icon),
        trailing: prop.isEdit ? Icon(Icons.edit) : null,
        onTap: () async {
          if (!prop.isEdit) return;
          final result = await showDialog<String>(
            context: context,
            builder: (ctx) => _onPress(textController, ctx, prop, ref),
          );
          if (result != null && result.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${prop.title} actualizado')),
            );
            // Aquí podríamos propagar el cambio al provider si se desea
          }
        },
      ),
    );
  }

  Widget _onPress(
    TextEditingController textController,
    BuildContext context,
    PropertyUser prop,
    WidgetRef ref,
  ) {
    return AlertDialog(
      title: Text('New ${prop.title}: '),
      content: TextField(
        controller: textController,
        decoration: const InputDecoration(
          hintText: "",
          border: OutlineInputBorder(),
        ),
        autofocus: true, // Abre el teclado automáticamente
      ),
      actions: <Widget>[
        TextButton(
          child: const Text('Cancelar'),
          onPressed: () {
            // Si cancela, devolvemos null
            Navigator.of(context).pop(null);
          },
        ),
        ElevatedButton(
          child: const Text('Aceptar'),
          onPressed: () async {
            final userNotifier = ref.read(appUserProvider.notifier);
            final newValue = prop.onEditSaved(
              userNotifier.state,
              textController.text,
            );
            await userNotifier.editUser(newValue);
            // 2. Una vez guardado con éxito, cerramos el diálogo devolviendo el texto (opcional)
            if (context.mounted) {
              Navigator.of(context).pop(textController.text);
            }
          },
        ),
      ],
    );
  }
}
