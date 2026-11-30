// ════════════════════════════════════════════════════════════════════════════════
// Codeunit 50271 "GJW Ensamblado Dims Almacen"
// Un pedido de ensamblado que entra o sale de un almacén con dimensiones
// predeterminadas «Mismo código» (ALM-FAB, ALM-GRAL, ALM-CAST: CC = INV,
// AC = PRO INVENTARIO) toma esas dimensiones solo, en la cabecera y en las líneas
// de producto de ese almacén.
//
// Por qué (24-nov-2026): ese día el inventario de las F- pasó a ALM-FAB. Los
// ensamblados de puertas y muebles se arman A MANO en BC (no pasan por el Power
// App ni por 50198), y quedaban con CC F-MADERAS / AC PRO FABRICACION en la
// cabecera y las líneas. Al registrar, el diario de producto rechazaba el
// movimiento: «El Cód. valor dimensión debe ser PRO INVENTARIO para Cód.
// dimensión AC para Almacén ALM-FAB» (PENS4405, PENS4412).
//
// Base App no lo resuelve sola:
//   - al cambiar el almacén de la cabecera recalcula la dimensión de la cabecera,
//     pero las líneas heredan la de la cabecera VIEJA;
//   - lo que el usuario teclea después en CC/AC pisa lo del almacén;
//   - el chequeo del documento (Assembly-Post.CheckDim) no mira el almacén: el
//     error sale recién al registrar el diario de producto.
//
// Qué hace:
//   1. Al validar "Location Code" (cabecera o línea) aplica las «Mismo código» del
//      almacén, para que el usuario vea la dimensión correcta en la página.
//   2. Justo antes de registrar (Assembly-Post OnBeforeOnRun) lo vuelve a aplicar
//      y guarda, así el pedido registrado y los movimientos quedan iguales.
//
// Solo toca dimensiones que el almacén exige con «Mismo código»: con cualquier otro
// valor BC no deja registrar, así que nunca cambia un pedido que habría pasado.
// Las líneas de recurso no tienen almacén y se quedan como están (la mano de obra y
// las máquinas siguen cargadas a la fábrica).
// ════════════════════════════════════════════════════════════════════════════════
codeunit 50271 "GJW Ensamblado Dims Almacen"
{
    var
        DimMgt: Codeunit DimensionManagement;

    [EventSubscriber(ObjectType::Table, Database::"Assembly Header", 'OnAfterValidateEvent', 'Location Code', false, false)]
    local procedure CabeceraAlCambiarAlmacen(var Rec: Record "Assembly Header"; var xRec: Record "Assembly Header"; CurrFieldNo: Integer)
    begin
        AplicarEnCabecera(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Assembly Line", 'OnAfterValidateEvent', 'Location Code', false, false)]
    local procedure LineaAlCambiarAlmacen(var Rec: Record "Assembly Line"; var xRec: Record "Assembly Line"; CurrFieldNo: Integer)
    begin
        AplicarEnLinea(Rec);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Assembly-Post", 'OnBeforeOnRun', '', false, false)]
    local procedure AntesDeRegistrar(var AssemblyHeader: Record "Assembly Header"; SuppressCommit: Boolean)
    var
        AssemblyLine: Record "Assembly Line";
    begin
        if AplicarEnCabecera(AssemblyHeader) then
            AssemblyHeader.Modify();

        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        AssemblyLine.SetRange(Type, AssemblyLine.Type::Item);
        AssemblyLine.SetFilter("Location Code", '<>%1', '');
        if AssemblyLine.FindSet(true) then
            repeat
                if AplicarEnLinea(AssemblyLine) then
                    AssemblyLine.Modify();
            until AssemblyLine.Next() = 0;
    end;

    local procedure AplicarEnCabecera(var AssemblyHeader: Record "Assembly Header"): Boolean
    var
        NuevoDimSetID: Integer;
    begin
        NuevoDimSetID := DimsMismoCodigo(AssemblyHeader."Location Code", AssemblyHeader."Dimension Set ID");
        if NuevoDimSetID = AssemblyHeader."Dimension Set ID" then
            exit(false);

        AssemblyHeader."Dimension Set ID" := NuevoDimSetID;
        DimMgt.UpdateGlobalDimFromDimSetID(NuevoDimSetID, AssemblyHeader."Shortcut Dimension 1 Code", AssemblyHeader."Shortcut Dimension 2 Code");
        exit(true);
    end;

    local procedure AplicarEnLinea(var AssemblyLine: Record "Assembly Line"): Boolean
    var
        NuevoDimSetID: Integer;
    begin
        if AssemblyLine.Type <> AssemblyLine.Type::Item then
            exit(false);

        NuevoDimSetID := DimsMismoCodigo(AssemblyLine."Location Code", AssemblyLine."Dimension Set ID");
        if NuevoDimSetID = AssemblyLine."Dimension Set ID" then
            exit(false);

        AssemblyLine."Dimension Set ID" := NuevoDimSetID;
        DimMgt.UpdateGlobalDimFromDimSetID(NuevoDimSetID, AssemblyLine."Shortcut Dimension 1 Code", AssemblyLine."Shortcut Dimension 2 Code");
        exit(true);
    end;

    // Devuelve el Dimension Set ID con las dimensiones «Mismo código» del almacén
    // puestas encima de DimSetID (el resto de dimensiones se conserva). Si el almacén
    // no exige nada, o ya cumple, devuelve el mismo DimSetID.
    local procedure DimsMismoCodigo(CodAlmacen: Code[10]; DimSetID: Integer): Integer
    var
        DefaultDimension: Record "Default Dimension";
        TempDimSetEntry: Record "Dimension Set Entry" temporary;
        HayCambio: Boolean;
    begin
        if CodAlmacen = '' then
            exit(DimSetID);

        DefaultDimension.SetRange("Table ID", Database::Location);
        DefaultDimension.SetRange("No.", CodAlmacen);
        DefaultDimension.SetRange("Value Posting", DefaultDimension."Value Posting"::"Same Code");
        if not DefaultDimension.FindSet() then
            exit(DimSetID);

        DimMgt.GetDimensionSet(TempDimSetEntry, DimSetID);
        repeat
            TempDimSetEntry.SetRange("Dimension Code", DefaultDimension."Dimension Code");
            if DefaultDimension."Dimension Value Code" = '' then begin
                // «Mismo código» en blanco = la dimensión tiene que ir vacía.
                if not TempDimSetEntry.IsEmpty() then begin
                    TempDimSetEntry.DeleteAll();
                    HayCambio := true;
                end;
            end else
                if TempDimSetEntry.FindFirst() then begin
                    if TempDimSetEntry."Dimension Value Code" <> DefaultDimension."Dimension Value Code" then begin
                        TempDimSetEntry.Validate("Dimension Value Code", DefaultDimension."Dimension Value Code");
                        TempDimSetEntry.Modify();
                        HayCambio := true;
                    end;
                end else begin
                    TempDimSetEntry.Init();
                    TempDimSetEntry."Dimension Set ID" := DimSetID;
                    TempDimSetEntry.Validate("Dimension Code", DefaultDimension."Dimension Code");
                    TempDimSetEntry.Validate("Dimension Value Code", DefaultDimension."Dimension Value Code");
                    TempDimSetEntry.Insert();
                    HayCambio := true;
                end;
        until DefaultDimension.Next() = 0;

        if not HayCambio then
            exit(DimSetID);

        TempDimSetEntry.Reset();
        exit(DimMgt.GetDimensionSetID(TempDimSetEntry));
    end;
}
