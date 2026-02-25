using System;
using System.Collections.Generic;

namespace SmGethdBKAV
{

    public class Invoice
    {
        public string InvoiceGUID { get; set; }
        public DateTime InvoiceDate { get; set; }
        public string BuyerCode { get; set; }
        public string BuyerName { get; set; }
        public int InvoiceStatusID { get; set; }
        public string BuyerTaxCode { get; set; }
        public int InvoiceTypeID { get; set; }
        public string BuyerUnitName { get; set; }
        public string InvoiceForm { get; set; }
        public string BuyerAddress { get; set; }
        public string InvoiceSerial { get; set; }
        public string BuyerBankAccount { get; set; }
        public int InvoiceNo { get; set; }
        public int ReceiveTypeID { get; set; }
        public object OriginalInvoiceIdentify { get; set; }
        public string ReceiverEmail { get; set; }
        public string Note { get; set; }
        public string ReceiverMobile { get; set; }
        public int PayMethodID { get; set; }
        public string ReceiverAddress { get; set; }
        public string ReceiverName { get; set; }
        public string CurrencyID { get; set; }
        public double SumDiscountAmount { get; set; }
        public double ExchangeRate { get; set; }
        public string BillCode { get; set; }
        public double SumItemAmount { get; set; }
        public double SumTaxAmount { get; set; }
        public double SumPaymentAmount { get; set; }
        public string SellerTaxCode { get; set; }
        public string UserDefine { get; set; }
        public string UIDefine { get; set; }
        public DateTime SignedDate { get; set; }
        public string InvoiceCode { get; set; }
    }

    public class ListInvoiceDetailsW
    {
        public bool IsDiscount { get; set; }
        public string ItemName { get; set; }
        public string UnitName { get; set; }
        public string ItemCode { get; set; }
        public double Qty { get; set; }
        public double Price { get; set; }
        public double Amount { get; set; }
        public int TaxRateID { get; set; }
        public double TaxRate { get; set; }
        public double TaxAmount { get; set; }
        public double DiscountRate { get; set; }
        public double DiscountAmount { get; set; }
        public double SVChargeAmount { get; set; }
        public int ItemTypeID { get; set; }
        public string UserDefineDetails { get; set; }
        public object IsIncrease { get; set; }
    }

    public class InvoiceDataWS
    {
        public Invoice Invoice { get; set; }
        public IList<ListInvoiceDetailsW> ListInvoiceDetailsWS { get; set; }
        public IList<object> ListInvoiceAttachFileWS { get; set; }
        public int PartnerInvoiceID { get; set; }
        public string PartnerInvoiceStringID { get; set; }
        public int InvoiceAction { get; set; }
        public bool IsIASendSMS { get; set; }
        public bool IsIADontSendSMS { get; set; }
        public bool IsIASendEmail { get; set; }
        public bool IsIADontSendEmail { get; set; }
        public bool IsIA_SendSMS_SendEmail { get; set; }
        public bool IsIA_DontSendSMS_SendEmail { get; set; }
        public bool IsIA_DontSendSMS_DontSendEmail { get; set; }
        public bool IsIAAutoSign { get; set; }
        public bool IsIADontAutoSign { get; set; }
        public bool IsIACheckMST { get; set; }
        public bool IsSetInvoiceNo { get; set; }
        public int TransactionID { get; set; }
        public object TransactionStringID { get; set; }
    }

}
