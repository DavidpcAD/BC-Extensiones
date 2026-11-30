// ════════════════════════════════════════════════════════════════════════════════
// PageExtension 50151 "GJW Job Ledger Entries Ext" extends "Job Ledger Entries" (92)
// Muestra "Realizado por" (username del login de la app) al lado de "Nº documento",
// y desde 1.2.30.0 Origen, Encargado, Bodega, Transportista y Digitado por.
// El "User ID" estándar no se toca (sigue siendo la cuenta de servicio DIGITACION-APP).
// ════════════════════════════════════════════════════════════════════════════════
pageextension 50151 "GJW Job Ledger Entries Ext" extends "Job Ledger Entries"
{
    layout
    {
        addafter("Document No.")
        {
            field("GJW Realizado Por"; Rec."GJW Realizado Por")
            {
                ApplicationArea = All;
                Caption = 'Realizado por';
                ToolTip = 'Usuario del login de la app que originó el movimiento (distinto del User ID de la cuenta de servicio).';
            }
            // Personas del movimiento (1.2.30.0): las mismas columnas que Movs. producto,
            // leídas de su Mov. producto (FlowFields, tableext 50169).
            field("GJW Origen"; Rec."GJW Origen")
            {
                ApplicationArea = All;
                ToolTip = 'App que registró el movimiento: Boletas o Digitación.';
            }
            field("GJW Encargado"; Rec."GJW Encargado")
            {
                ApplicationArea = All;
                ToolTip = 'Boletas: encargado que solicitó y recibió el material.';
            }
            field("GJW Bodega"; Rec."GJW Bodega")
            {
                ApplicationArea = All;
                ToolTip = 'Boletas: bodeguero que despachó el material.';
            }
            field("GJW Transportista"; Rec."GJW Transportista")
            {
                ApplicationArea = All;
                ToolTip = 'Boletas: transportista que llevó el material a la obra.';
            }
            field("GJW Digitado Por"; Rec."GJW Digitado Por")
            {
                ApplicationArea = All;
                ToolTip = 'Digitación: persona que digitó la boleta.';
            }
        }
    }
}
