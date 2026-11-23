*+--------------------------------------------------------------------
*+
*+
*+
*+    Programa  : dbuxlsclass.prg
*+
*+
*+
*+     Sistema:
*+
*+     Linguagem: Harbour
*+
*+     Autor: jcassiano
*+
*+     Copyright (c) 2024,  jcassiano
*+
*+     
*+
*+
*+
*+    Documentado em 15-Out-2026 as  2:12 pm
*+
*+
*+
*+--------------------------------------------------------------------
*+

#INCLUDE "hbclass.ch"

REQUEST HB_CODEPAGE_UTF8EX


*+--------------------------------------------------------------------
*+
*+
*+
*+    Procedure Fazerxlsclass()
*+
*+
*+
*+--------------------------------------------------------------------
*+
*+
*+
PROCEDURE Fazerxlsclass()

LOCAL oExcel,oSheet1,oSheet2
LOCAL nBorder,nFont,nNumFmt,nNumFmt1,nFill1,nFill2
LOCAL nStyle,nStyle1,nStyle2
LOCAL oDrawing,cPicturePath
LOCAL aSTRU
LOCAL nFIELDS
LOCAL nPOS
LOCAL i, evalor

//hb_cdpSelect('UTF8EX')


oExcel               := WorkBook():New(alias()+".xlsx")
oExcel:lFormulaPrefix := .T.
nNumFmt              := oExcel:NewFormat("#,##0.000")
nNumFmt1             := oExcel:NewFormat("#,##0.00")
oSheet1              := oExcel:WorkSheet(alias())
oSheet1:paperSize    := 9   // A4
oSheet1:lLandscape   := .T.
oSheet1:leftMargin   := 0.5
oSheet1:rightMargin  := 0.5
oSheet1:topMargin    := 0.5
oSheet1:bottomMargin := 0.5
oSheet1:RowDetail(5,49.5)   // NEW method
nFill1 := oExcel:NewFillPattern(1,"FFEEEEEE","FFFFFFCC")
nFill2 := oExcel:NewFillPattern(1,"FFDDDDDD","FFEEEEEE")

// NewFont( cFont, nFontSize, lBold, lItalic, lUnderline, lStrike, cRGB )
nFont   := oExcel:NewFont("Tahoma",16,.T.,.F.,.F.,.F.,"FFFF0000")
nBorder := oExcel:NewBorder(1,1,1,1,0)

// NewStyle( nFont, nBorder, nFill, nVA, nHA, nNumFormat, nRotation, lWrap )
nStyle  := oExcel:NewStyle(nFont,nBorder,nFill1,2,2)
nStyle1 := oExcel:NewStyle(,,,,,nNumFmt)
nStyle2 := oExcel:NewStyle(,nBorder,,,,nNumFmt1)

aSTRU   := DBStruct()
nFIELDS := Len(aSTRU)
nPOS    := 1

IF lDOCCAB
   FOR i := 1 TO nFIELDS
      evalor := ALLTRIM(astru[i, 1]) + "," + astru[i, 2]
      IF astru[i, 2] = "C" .OR. astru[i, 2] = "N"
         evalor += "," + ALLTRIM(STR(astru[i, 3], 8, 0))
      ENDIF
      IF astru[i, 2] = "N"
         evalor += "," + ALLTRIM(STR(astru[i, 4], 8, 0))
      ENDIF
      oSheet1:Cell( { nPOS, i }, evalor )
   NEXT i
   nPOS++
ENDIF

IF lDOCDAD
   dbgotop()
   WHILE .NOT. EOF()
      FOR i := 1 TO nFIELDS
         evalor := HB_FIELDGET(i)
         IF VALTYPE(evalor) = "C"
            evalor := FixSRTExtendido(evalor, .T., .T., .T., .T., .T.)
         ENDIF
         IF .NOT. EMPTY(evalor)
            oSheet1:Cell( { nPOS, i }, evalor )
         ENDIF
      NEXT i
      nPOS++
      ZEI_FORT(nLASTREC, , , 1)
      dbskip()
   ENDDO
ENDIF

oExcel:Save()

hb_cdpSelect('PTISO')

Return .t.

*+ EOF: dbuxlsclass.prg
*+