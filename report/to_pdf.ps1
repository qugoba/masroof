# Converts the report to PDF with Microsoft Word and prints the page count.
# Usage (from the project root): powershell -File report\to_pdf.ps1
$docx = (Resolve-Path "report\202513056-Task2.docx").Path
$pdf = [IO.Path]::ChangeExtension($docx, ".pdf")
$word = New-Object -ComObject Word.Application
$word.Visible = $false
try {
    $doc = $word.Documents.Open($docx, $false, $true)
    $pages = $doc.ComputeStatistics(2)   # wdStatisticPages
    $words = $doc.ComputeStatistics(0)   # wdStatisticWords
    $doc.ExportAsFixedFormat($pdf, 17)   # wdExportFormatPDF
    $doc.Close($false)
    "pages=$pages words=$words"
} finally {
    $word.Quit()
}
