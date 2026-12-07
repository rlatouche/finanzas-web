import { createClient } from "@supabase/supabase-js";
import fs from "node:fs";
import zlib from "node:zlib";

const SUPABASE_URL = process.env.SUPABASE_URL;
const SUPABASE_ANON_KEY = process.env.SUPABASE_ANON_KEY;
const APP_EMAIL = process.env.APP_EMAIL;
const APP_PASSWORD = process.env.APP_PASSWORD;

const archivo = process.argv[2];
const modoReal = process.argv.includes("--ejecutar");

if (!archivo) {
  console.error(
    "Uso: node scripts/restaurar-backup.mjs <archivo.json.gz> [--ejecutar]",
  );
  process.exit(1);
}

if (!SUPABASE_URL || !SUPABASE_ANON_KEY || !APP_EMAIL || !APP_PASSWORD) {
  console.error("❌ Faltan variables de entorno de Supabase.");
  process.exit(1);
}

const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// Orden respetando llaves foráneas (padres primero, transacciones al final)
const ORDEN_INSERCION = [
  "monedas",
  "tasa_monedas",
  "cuentas",
  "categorias",
  "beneficiarios",
  "plantillas_asientos",
  "transacciones",
];

async function insertarPorLotes(tabla, filas) {
  const LOTE = 500;
  for (let i = 0; i < filas.length; i += LOTE) {
    const bloque = filas.slice(i, i + LOTE);
    // upsert actualiza si el ID ya existe o inserta si fue borrado
    const { error } = await supabase.from(tabla).upsert(bloque);
    if (error) {
      throw new Error(
        `Error restaurando '${tabla}' (lote ${i}): ${error.message}`,
      );
    }
  }
}

async function restaurar() {
  const raw = fs.readFileSync(archivo);
  const jsonStr = archivo.endsWith(".gz")
    ? zlib.gunzipSync(raw).toString("utf-8")
    : raw.toString("utf-8");

  const backup = JSON.parse(jsonStr);
  console.log(`📂 Respaldo cargado (${backup.meta?.fecha_utc})`);

  if (!modoReal) {
    console.log(
      "🛡️  MODO SIMULACIÓN (--dry-run): No se escribirá nada en Supabase.",
    );
    for (const tabla of ORDEN_INSERCION) {
      const cant = backup.datos?.[tabla]?.length || 0;
      console.log(`   - Listo para restaurar '${tabla}': ${cant} registros`);
    }
    console.log(
      "\nPara aplicar realmente en Supabase, añade --ejecutar al comando.",
    );
    return;
  }

  console.log("🔐 Autenticando en Supabase...");
  const { error: authError } = await supabase.auth.signInWithPassword({
    email: APP_EMAIL,
    password: APP_PASSWORD,
  });
  if (authError) throw new Error(authError.message);

  for (const tabla of ORDEN_INSERCION) {
    const filas = backup.datos?.[tabla] || [];
    process.stdout.write(
      `⬆️  Restaurando ${tabla} (${filas.length} filas)... `,
    );
    if (filas.length > 0) {
      await insertarPorLotes(tabla, filas);
    }
    console.log("OK");
  }

  console.log("✅ Restauración completada.");
}

restaurar().catch((err) => {
  console.error("❌ Error:", err.message);
  process.exit(1);
});
