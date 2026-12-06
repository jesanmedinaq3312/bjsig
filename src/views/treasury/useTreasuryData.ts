import { useEffect, useState } from "react";
import { useToast } from "@/components/Toast";
import { supabase } from "@/lib/supabase";
import type { CashTx } from "@/lib/finance";
import type { ExternalService, Supplier, TreasuryTx } from "./types";

export function useTreasuryData(dateFrom: string, dateTo: string) {
  const [transactions, setTransactions] = useState<TreasuryTx[]>([]);
  const [suppliers, setSuppliers] = useState<Supplier[]>([]);
  const [services, setServices] = useState<ExternalService[]>([]);
  const [loading, setLoading] = useState(true);
  const [allTx, setAllTx] = useState<CashTx[]>([]);
  const toast = useToast();

  async function fetchAllSummaryRows(from: string, to: string): Promise<CashTx[]> {
    const page = 1000;
    const rows: CashTx[] = [];
    for (let offset = 0; ; offset += page) {
      let query = supabase
        .from("treasury_transactions")
        .select("type,amount,status,transaction_date,payment_method")
        .order("transaction_date", { ascending: true })
        .range(offset, offset + page - 1);
      if (from) query = query.gte("transaction_date", from);
      if (to) query = query.lte("transaction_date", to);
      const { data, error } = await query;
      if (error) throw new Error(error.message);
      const batch = (data ?? []) as CashTx[];
      rows.push(...batch);
      if (batch.length < page) break;
    }
    return rows;
  }

  async function reload() {
    setLoading(true);
    try {
      let txQuery = supabase
        .from("treasury_transactions")
        .select("*")
        .order("transaction_date", { ascending: false })
        .limit(500);
      if (dateFrom) txQuery = txQuery.gte("transaction_date", dateFrom);
      if (dateTo) txQuery = txQuery.lte("transaction_date", dateTo);
      const [txRes, suppliersRes, servicesRes, summaryRows] = await Promise.all([
        txQuery,
        supabase.from("suppliers").select("*").order("name"),
        supabase.from("external_services").select("*").order("service_name"),
        fetchAllSummaryRows(dateFrom, dateTo),
      ]);
      if (txRes.data) setTransactions(txRes.data as TreasuryTx[]);
      if (suppliersRes.data) setSuppliers(suppliersRes.data as Supplier[]);
      if (servicesRes.data) setServices(servicesRes.data as ExternalService[]);
      setAllTx(summaryRows);
    } catch (error) {
      toast.error("Error al cargar", (error as Error).message);
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    void reload();
  }, [dateFrom, dateTo]); // eslint-disable-line react-hooks/exhaustive-deps -- reload intentionally follows the date range

  return { transactions, suppliers, services, loading, allTx, reload };
}
