// lib/providers/invoice_provider.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/invoice.dart';

class InvoiceProvider with ChangeNotifier {
  final SupabaseClient _supabase;
  
  List<Invoice> _invoices = [];
  bool _isLoading = false;
  String? _lastError;
  
  List<Invoice> get invoices => _invoices;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;
  
  double get totalPending => _invoices
      .where((i) => i.status == 'pending')
      .fold(0, (sum, i) => sum + i.totalAmount);
  
  double get totalPaid => _invoices
      .where((i) => i.status == 'paid')
      .fold(0, (sum, i) => sum + i.totalAmount);
  
  double get totalOverdue => _invoices
      .where((i) => i.isOverdue)
      .fold(0, (sum, i) => sum + i.totalAmount);
  
  InvoiceProvider(this._supabase);
  
  Future<void> init() async {
    await loadInvoices();
  }
  
  Future<void> loadInvoices() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _supabase
          .from('invoices')
          .select()
          .order('created_at', ascending: false);
      
      _invoices = response.map((e) => Invoice.fromMap(e)).toList();
      _lastError = null;
    } catch (e) {
      debugPrint('InvoiceProvider error: $e');
      _lastError = e.toString();
      _invoices = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> loadInvoicesForCustomer(String customerId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _supabase
          .from('invoices')
          .select()
          .eq('customer_id', customerId)
          .order('created_at', ascending: false);
      
      _invoices = response.map((e) => Invoice.fromMap(e)).toList();
    } catch (e) {
      debugPrint('InvoiceProvider error: $e');
      _lastError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> markAsPaid(String invoiceId) async {
    try {
      await _supabase
          .from('invoices')
          .update({
            'status': 'paid',
            'paid_at': DateTime.now().toIso8601String(),
          })
          .eq('id', invoiceId);
      
      await loadInvoices();
    } catch (e) {
      debugPrint('Error marking invoice as paid: $e');
    }
  }
  
  Future<void> createInvoice({
    required String customerId,
    String? shipmentId,
    required double amount,
    required double taxAmount,
    required String description,
    DateTime? dueDate,
  }) async {
    try {
      await _supabase.from('invoices').insert({
        'customer_id': customerId,
        if (shipmentId != null) 'shipment_id': shipmentId,
        'amount': amount,
        'tax_amount': taxAmount,
        'total_amount': amount + taxAmount,
        'description': description,
        if (dueDate != null) 'due_date': dueDate.toIso8601String(),
      });
      await loadInvoices();
    } catch (e) {
      debugPrint('Error creating invoice: $e');
    }
  }
}