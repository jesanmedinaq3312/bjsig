update public.saas_public_landing_settings
set hero_description = 'Conecta la gestión de personas, la asistencia y la prevención por empresa, con módulos y accesos configurables para cada equipo.'
where singleton = true
  and hero_description = 'Administra personas, asistencia, turnos, prevención, documentos y procesos internos desde una plataforma SaaS. Configura módulos, permisos e identidad para cada empresa.';
