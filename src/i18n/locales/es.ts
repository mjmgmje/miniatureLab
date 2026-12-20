export default {
  app: {
    name: 'MiniatureLab',
    tagline: 'Taller personal de miniaturas',
  },
  tabs: {
    explore: 'Explorar',
    collection: 'Colección',
    lab: 'Laboratorio',
    paints: 'Pinturas',
    profile: 'Perfil',
  },
  common: {
    comingLater: 'Disponible en una fase posterior',
    notConfigured: 'Sin configurar',
    projects: 'Proyectos',
    backToCollection: 'Volver a Colección',
  },
  explore: {
    title: 'Explorar',
    emptyTitle: 'El catálogo aún no está disponible',
    emptyBody:
      'Todavía no hay una fuente permitida para sincronizar miniaturas. Esta pantalla no muestra datos de ejemplo ni un catálogo inventado.',
  },
  collection: {
    title: 'Colección',
    emptyTitle: 'Tu colección está vacía',
    emptyBody:
      'Cuando el catálogo y tu cuenta estén configurados, aquí aparecerán tus miniaturas. Ahora no hay ninguna instancia guardada.',
    openProjects: 'Ver proyectos',
  },
  projects: {
    title: 'Proyectos',
    emptyTitle: 'No hay proyectos',
    emptyBody:
      'Los proyectos, bandas o ejércitos se crearán cuando la colección esté disponible. Esta lista está vacía a propósito.',
  },
  lab: {
    title: 'Laboratorio',
    emptyTitle: 'El laboratorio aún no genera esquemas',
    emptyBody:
      'La generación con IA requiere Supabase y OpenAI configurados en el servidor. Esta fase no simula esas respuestas.',
  },
  paints: {
    title: 'Pinturas',
    emptyTitle: 'No hay catálogo de pinturas',
    emptyBody:
      'No se ha importado ningún catálogo de Vallejo, Citadel ni Army Painter. No se muestran nombres, referencias ni colores inventados.',
  },
  auth: {
    loginTitle: 'Iniciar sesión',
    loginBody:
      'MiniatureLab es una aplicación personal. Solo la cuenta de Google autorizada puede entrar. El acceso se abre en el navegador del sistema, no en una vista web embebida.',
    googleButton: 'Continuar con Google',
    callbackTitle: 'Completando el acceso',
    callbackBody: 'Estamos cerrando el inicio de sesión con Google.',
    callbackError: 'No se pudo completar el inicio de sesión.',
  },
  profile: {
    title: 'Perfil',
    emptyTitle: 'Supabase no está disponible en este entorno',
    emptyBody:
      'El inicio de sesión con Google y Supabase se configurará en una fase posterior. No hay una sesión simulada.',
    supabaseMissing: 'Supabase no está configurado en este entorno. No hay una sesión simulada.',
    supabasePresent: 'Hay variables públicas de Supabase, pero la autenticación todavía no está implementada.',
    accountTitle: 'Tu cuenta',
    displayName: 'Nombre visible',
    saveProfile: 'Guardar perfil',
    saved: 'Perfil guardado.',
    signOut: 'Cerrar sesión',
    deleteAccount: 'Eliminar cuenta',
    deleteConfirm:
      'Se borrarán tu perfil, tus datos privados y tus archivos. Esta acción no se puede deshacer.',
    cancel: 'Cancelar',
    language: 'Idioma',
    spanish: 'Español',
    english: 'English',
  },
} as const;
