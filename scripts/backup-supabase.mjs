import { createClient } from "@supabase/supabase-js";
import fs from "node:fs";
import zlib from "node:zlib";

const SUPABASE_URL = process.env.SUPABASE_URL;
const SUPABASE_ANON_KEY = process.env.SUPABASE_ANON_KEY;
const APP_EMAIL = process.env.APP_EMAIL;
const APP_PASSWORD = process.env.APP_PASSWORD;

if (!SUPABASE_URL || !SUPABASE_ANON_KEY || !APP_EMAIL || !APP_PASSWORD) {
  console.error("❌ Faltan variables de entorno de Supabase.");
  process.exit(1);
}

const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// Lista completa de tablas a respaldar (sin la ya eliminada tasas_cambio)
const TABLAS = [
  "monedas",
  "tasa_monedas",
  "cuentas",
  "categorias",
  "subcategorias",
  "beneficiarios",
  "plantillas",
  "transacciones",
];

async function descargarTablaCompleta(nombreTabla) {
  const TAMANO_PAGINA = 1000;
  let desde = 0;
  let filasTotales = [];

  while (true) {
    const { data, error } = await supabase
      .from(nombreTabla)
      .select("*")
      .range(desde, desde + TAMANO_PAGINA - 1);

    if (error) {
      throw new Error(`Error leyendo tabla '${nombreTabla}': ${error.message}`);
    }

    if (!data || data.length === 0) break;

    filasTotales = filasTotales.concat(data);
    if (data.length < TAMANO_PAGINA) break;
    desde += TAMANO_PAGINA;
  }

  return filasTotales;
}

async function ejecutarBackup() {
  console.log("🔐 Iniciando sesión en Supabase...");
  const { error: authError } = await supabase.auth.signInWithPassword({
    email: APP_EMAIL,
    password: APP_PASSWORD,
  });

  if (authError) {
    throw new Error(`Error de autenticación: ${authError.message}`);
  }

  const fechaHoy = new Date().toISOString().slice(0, 10); // YYYY-MM-DD
  const respaldo = {
    meta: {
      fecha_utc: new Date().toISOString(),
      version: "2.0",
      origen: "finanzas-web",
    },
    datos: {},
  };

  for (const tabla of TABLAS) {
    process.stdout.write(`📦 Exportando ${tabla}... `);
    const registros = await descargarTablaCompleta(tabla);
    respaldo.datos[tabla] = registros;
    console.log(`${registros.length} registros.`);
  }

  const jsonString = JSON.stringify(respaldo);
  const comprimido = zlib.gzipSync(Buffer.from(jsonString, "utf-8"));

  fs.mkdirSync("backups_tmp", { recursive: true });
  const nombreArchivo = `backups_tmp/finanzas-backup-${fechaHoy}.json.gz`;
  fs.writeFileSync(nombreArchivo, comprimido);

  const pesoKB = (comprimido.length / 1024).toFixed(2);
  console.log(`✅ Respaldo generado: ${nombreArchivo} (${pesoKB} KB)`);
}

ejecutarBackup().catch((err) => {
  console.error("❌ Fallo en el backup:", err.message);
  process.exit(1);
});
