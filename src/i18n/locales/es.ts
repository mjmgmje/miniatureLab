export default {
  app: {
    name: 'MiniatureLab',
    tagline: 'Taller personal de miniaturas',
    temporaryIcon: 'Marcador temporal: el icono real aún no está en el proyecto.',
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
  profile: {
    title: 'Perfil',
    emptyTitle: 'La cuenta aún no está disponible',
    emptyBody:
      'El inicio de sesión con Google y Supabase se configurará en una fase posterior. No hay una sesión simulada.',
    supabaseMissing: 'Supabase no está configurado en este entorno.',
    supabasePresent: 'Hay variables públicas de Supabase, pero la autenticación todavía no está implementada.',
    language: 'Idioma',
    spanish: 'Español',
    english: 'English',
  },
} as const;
