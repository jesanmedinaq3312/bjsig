import { useEffect, useState } from "react";
import { useToast } from "@/components/Toast";
import { supabase } from "@/lib/supabase";
import type { EppDelivery, EppItem, EppReturn, EppStock } from "./types";

export function useEppWarehouseData() {
  const [items, setItems] = useState<EppItem[]>([]);
  const [stock, setStock] = useState<EppStock[]>([]);
  const [deliveries, setDeliveries] = useState<EppDelivery[]>([]);
  const [returns, setReturns] = useState<EppReturn[]>([]);
  const [loading, setLoading] = useState(true);
  const toast = useToast();

  async function loadAll() {
    setLoading(true);
    try {
      const [itemsRes, stockRes, delRes, retRes] = await Promise.all([
        supabase.from("epp_items").select("*").order("name"),
        supabase.from("epp_stock").select("*").order("size_label"),
        supabase
          .from("epp_deliveries")
          .select("*")
          .order("delivery_date", { ascending: false })
          .limit(200),
        supabase
          .from("epp_returns")
          .select("*")
          .order("return_date", { ascending: false })
          .limit(200),
      ]);
      if (itemsRes.data) setItems(itemsRes.data as EppItem[]);
      if (stockRes.data) setStock(stockRes.data as EppStock[]);
      if (delRes.data) setDeliveries(delRes.data as EppDelivery[]);
      if (retRes.data) setReturns(retRes.data as EppReturn[]);
      const queryErrors = [itemsRes.error, stockRes.error, delRes.error, retRes.error].filter(
        Boolean,
      );
      if (queryErrors.length > 0) {
        const permissionDenied = queryErrors.some((error) =>
          /permission denied|row-level security/i.test(error?.message ?? ""),
        );
        toast.warning(
          permissionDenied ? "Permisos EPP pendientes" : "Carga EPP parcial",
          permissionDenied
            ? "Aplica la migración 20260918_0001_worker_portal_preview_and_epp_rls.sql en Supabase para habilitar el tenant activo."
            : queryErrors
                .map((error) => error?.message)
                .filter(Boolean)
                .join(" · "),
        );
      }
    } catch (e) {
      toast.error("Error al cargar", (e as Error).message);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    void loadAll();
  }, []); // eslint-disable-line react-hooks/exhaustive-deps -- load once on mount; refreshes are explicit

  return { items, stock, deliveries, returns, loading, loadAll };
}
