tableextension 50169 JobLedgerEntryExt extends "Job Ledger Entry"
{
    fields
    {
        field(50100; "ID Boleta Entrega"; Code[30])
        {
            DataClassification = CustomerContent;
            Caption = 'ID Boleta Entrega';
        }
        field(50110; "GJW Realizado Por"; Text[50])
        {
            Caption = 'Realizado por';
            DataClassification = CustomerContent;
        }

        // ─── Personas del movimiento (1.2.30.0) ───────────────────────────────────────
        // Las mismas columnas que Movs. producto (tableext 50135), leídas del Mov. producto
        // del consumo: "Ledger Entry No." es el Nº de mov. producto cuando el movimiento de
        // proyecto es de un artículo. Como son FlowFields no hay que copiar ni completar nada:
        // lo que se estampa en el Mov. producto (Boletas, Digitación, histórico) se ve acá.
        // El filtro por "Item No." = "No." evita leer un Mov. producto ajeno cuando el
        // movimiento es de recurso o de cuenta (ahí "Ledger Entry No." apunta a otra tabla).
        field(50111; "GJW Origen"; Text[20])
        {
            Caption = 'Origen';
            FieldClass = FlowField;
            CalcFormula = lookup("Item Ledger Entry"."GJW Origen" where("Entry No." = field("Ledger Entry No."), "Item No." = field("No.")));
            Editable = false;
        }

        field(50112; "GJW Encargado"; Text[100])
        {
            Caption = 'Encargado';
            FieldClass = FlowField;
            CalcFormula = lookup("Item Ledger Entry"."GJW Encargado" where("Entry No." = field("Ledger Entry No."), "Item No." = field("No.")));
            Editable = false;
        }

        field(50113; "GJW Bodega"; Text[100])
        {
            Caption = 'Bodega';
            FieldClass = FlowField;
            CalcFormula = lookup("Item Ledger Entry"."GJW Bodega" where("Entry No." = field("Ledger Entry No."), "Item No." = field("No.")));
            Editable = false;
        }

        field(50114; "GJW Transportista"; Text[100])
        {
            Caption = 'Transportista';
            FieldClass = FlowField;
            CalcFormula = lookup("Item Ledger Entry"."GJW Transportista" where("Entry No." = field("Ledger Entry No."), "Item No." = field("No.")));
            Editable = false;
        }

        field(50115; "GJW Digitado Por"; Text[100])
        {
            Caption = 'Digitado por';
            FieldClass = FlowField;
            CalcFormula = lookup("Item Ledger Entry"."GJW Digitado Por" where("Entry No." = field("Ledger Entry No."), "Item No." = field("No.")));
            Editable = false;
        }
    }
}