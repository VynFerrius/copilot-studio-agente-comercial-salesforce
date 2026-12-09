# Carga datos de demostración (cuentas, contactos y oportunidades ficticios) en Salesforce
# a través de una conexión de Salesforce de Power Platform ya autenticada.
#
# Requisitos:
#   - Azure CLI con sesión iniciada (az login) con el usuario propietario de la conexión.
#   - La conexión de Salesforce creada y en estado "Connected" en el entorno.
#
# Uso:
#   .\cargar-datos-demo.ps1 -EnvironmentId <id-del-entorno> -ConnectionId <id-de-la-conexion>
#   (opcional) -AzureConfigDir <carpeta> para usar un perfil de Azure CLI distinto del predeterminado.
param(
    [Parameter(Mandatory)] [string]$EnvironmentId,
    [Parameter(Mandatory)] [string]$ConnectionId,
    [string]$AzureConfigDir
)
$ErrorActionPreference = "Stop"
if ($AzureConfigDir) { $env:AZURE_CONFIG_DIR = $AzureConfigDir }

$paToken = az account get-access-token --resource "https://service.powerapps.com/" --query accessToken -o tsv
$conn = Invoke-RestMethod -Headers @{ Authorization = "Bearer $paToken" } "https://api.powerapps.com/providers/Microsoft.PowerApps/apis/shared_salesforce/connections/$ConnectionId`?api-version=2016-11-01&`$filter=environment eq '$EnvironmentId'"
if ($conn.properties.statuses[0].status -ne "Connected") { throw "La conexión no está autenticada: $($conn.properties.statuses | ConvertTo-Json -Compress)" }
# connectionRuntimeUrl puede venir vacío; testLinks contiene la URL base del runtime de la conexión.
$runtime = $conn.properties.testLinks.requestUri -replace '/testconnection$', ''
$hubToken = az account get-access-token --resource "https://apihub.azure.com" --query accessToken -o tsv
$h = @{ Authorization = "Bearer $hubToken"; Accept = "application/json" }

function New-SfRecord($table, $record) {
    $json = $record | ConvertTo-Json -Depth 4
    $r = Invoke-RestMethod -Method Post -Headers $h -ContentType "application/json; charset=utf-8" -Body ([Text.Encoding]::UTF8.GetBytes($json)) "$runtime/v2/datasets/default/tables/$table/items"
    return $r.Id
}

$accounts = @(
    @{ Name = "Ferrovías Ibéricas"; Industry = "Transportation"; Type = "Customer - Direct"; BillingCity = "Madrid"; BillingCountryCode = "ES"; AnnualRevenue = 3200000000; NumberOfEmployees = 14500; Phone = "+34 910 000 101"; Website = "https://ferrovias-ibericas.example"; Description = "Operador ferroviario. Cliente de sistemas de ticketing y control de tráfico." }
    @{ Name = "Aeropuertos del Sur"; Industry = "Transportation"; Type = "Customer - Direct"; BillingCity = "Sevilla"; BillingCountryCode = "ES"; AnnualRevenue = 1450000000; NumberOfEmployees = 6200; Phone = "+34 954 000 202"; Website = "https://aeropuertos-sur.example"; Description = "Gestor aeroportuario. Interés en gestión de tráfico aéreo y ciberseguridad." }
    @{ Name = "Organismo de Defensa (demo)"; Industry = "Government"; Type = "Customer - Direct"; BillingCity = "Madrid"; BillingCountryCode = "ES"; AnnualRevenue = 0; NumberOfEmployees = 120000; Phone = "+34 913 000 303"; Description = "Organismo público. Programas de simulación, radares y comunicaciones seguras." }
    @{ Name = "Energía Atlántica"; Industry = "Energy"; Type = "Prospect"; BillingCity = "Bilbao"; BillingCountryCode = "ES"; AnnualRevenue = 5800000000; NumberOfEmployees = 9800; Phone = "+34 944 000 404"; Website = "https://energia-atlantica.example"; Description = "Utility eléctrica. Proyecto de digitalización de redes y gemelo digital." }
    @{ Name = "Banco Mediterráneo"; Industry = "Banking"; Type = "Customer - Channel"; BillingCity = "Valencia"; BillingCountryCode = "ES"; AnnualRevenue = 2100000000; NumberOfEmployees = 7300; Phone = "+34 963 000 505"; Website = "https://banco-mediterraneo.example"; Description = "Entidad financiera. Modernización del core bancario y servicios cloud." }
    @{ Name = "Servicio de Salud Regional"; Industry = "Healthcare"; Type = "Prospect"; BillingCity = "Barcelona"; BillingCountryCode = "ES"; AnnualRevenue = 0; NumberOfEmployees = 45000; Phone = "+34 932 000 606"; Description = "Servicio público de salud. Historia clínica electrónica e IA diagnóstica." }
    @{ Name = "Metro Metropolitano (demo)"; Industry = "Transportation"; Type = "Customer - Direct"; BillingCity = "Ciudad de México"; BillingCountryCode = "MX"; AnnualRevenue = 900000000; NumberOfEmployees = 15000; Phone = "+52 55 0000 0707"; Description = "Operador de metro. Sistemas de peaje, señalización y videovigilancia." }
    @{ Name = "Agencia Espacial Continental (demo)"; Industry = "Government"; Type = "Customer - Direct"; BillingCity = "París"; BillingCountryCode = "FR"; AnnualRevenue = 0; NumberOfEmployees = 2500; Description = "Programas de segmento terreno y vigilancia espacial." }
)

$contacts = @{
    "Ferrovías Ibéricas" = @(
        @{ FirstName = "Laura"; LastName = "Martín Gómez"; Title = "Directora de Sistemas"; Email = "laura.martin@ferrovias-ibericas.example"; Phone = "+34 600 100 101" }
        @{ FirstName = "Javier"; LastName = "Ruiz Ortega"; Title = "Jefe de Compras"; Email = "javier.ruiz@ferrovias-ibericas.example"; Phone = "+34 600 100 102" })
    "Aeropuertos del Sur" = @(
        @{ FirstName = "Carmen"; LastName = "López Vidal"; Title = "CIO"; Email = "carmen.lopez@aeropuertos-sur.example"; Phone = "+34 600 200 201" }
        @{ FirstName = "Andrés"; LastName = "Navarro Pérez"; Title = "Responsable de Ciberseguridad"; Email = "andres.navarro@aeropuertos-sur.example"; Phone = "+34 600 200 202" })
    "Organismo de Defensa (demo)" = @(
        @{ FirstName = "Coronel Miguel"; LastName = "Herrera Sanz"; Title = "Jefe de Programas"; Email = "m.herrera@defensa-demo.example"; Phone = "+34 600 300 301" })
    "Energía Atlántica" = @(
        @{ FirstName = "Iñaki"; LastName = "Etxeberria Goñi"; Title = "Director de Transformación Digital"; Email = "inaki.etxeberria@energia-atlantica.example"; Phone = "+34 600 400 401" }
        @{ FirstName = "Sara"; LastName = "Ibarra Ugarte"; Title = "Responsable de Redes"; Email = "sara.ibarra@energia-atlantica.example"; Phone = "+34 600 400 402" })
    "Banco Mediterráneo" = @(
        @{ FirstName = "Pablo"; LastName = "Ferrer Llopis"; Title = "CTO"; Email = "pablo.ferrer@banco-mediterraneo.example"; Phone = "+34 600 500 501" })
    "Servicio de Salud Regional" = @(
        @{ FirstName = "Marta"; LastName = "Puig Soler"; Title = "Directora de Innovación"; Email = "marta.puig@salud-regional.example"; Phone = "+34 600 600 601" })
    "Metro Metropolitano (demo)" = @(
        @{ FirstName = "Alejandro"; LastName = "Hernández Ríos"; Title = "Gerente de Tecnología"; Email = "a.hernandez@metro-demo.example"; Phone = "+52 55 1000 0701" })
    "Agencia Espacial Continental (demo)" = @(
        @{ FirstName = "Claire"; LastName = "Dubois"; Title = "Programme Manager"; Email = "claire.dubois@espacial-demo.example"; Phone = "+33 6 00 00 08 01" })
}

$opps = @(
    @{ Account = "Ferrovías Ibéricas"; Name = "Renovación ticketing alta velocidad"; StageName = "Proposal/Price Quote"; Amount = 12500000; CloseDate = "2027-03-31"; Probability = 60 }
    @{ Account = "Ferrovías Ibéricas"; Name = "Mantenimiento predictivo de flota"; StageName = "Qualification"; Amount = 4200000; CloseDate = "2027-06-30"; Probability = 20 }
    @{ Account = "Aeropuertos del Sur"; Name = "SOC gestionado 24x7"; StageName = "Negotiation/Review"; Amount = 3800000; CloseDate = "2027-01-31"; Probability = 80 }
    @{ Account = "Aeropuertos del Sur"; Name = "Sistema de gestión de tráfico aéreo"; StageName = "Needs Analysis"; Amount = 18000000; CloseDate = "2027-09-30"; Probability = 30 }
    @{ Account = "Organismo de Defensa (demo)"; Name = "Simuladores de entrenamiento"; StageName = "Id. Decision Makers"; Amount = 25000000; CloseDate = "2027-12-15"; Probability = 40 }
    @{ Account = "Energía Atlántica"; Name = "Gemelo digital de la red eléctrica"; StageName = "Prospecting"; Amount = 6500000; CloseDate = "2027-05-31"; Probability = 10 }
    @{ Account = "Banco Mediterráneo"; Name = "Migración core bancario a cloud"; StageName = "Value Proposition"; Amount = 9200000; CloseDate = "2027-04-30"; Probability = 50 }
    @{ Account = "Banco Mediterráneo"; Name = "Plataforma antifraude con IA"; StageName = "Closed Won"; Amount = 2100000; CloseDate = "2026-11-15"; Probability = 100 }
    @{ Account = "Servicio de Salud Regional"; Name = "Historia clínica electrónica"; StageName = "Perception Analysis"; Amount = 7400000; CloseDate = "2027-07-31"; Probability = 35 }
    @{ Account = "Metro Metropolitano (demo)"; Name = "Videovigilancia inteligente en estaciones"; StageName = "Proposal/Price Quote"; Amount = 5600000; CloseDate = "2027-02-28"; Probability = 65 }
    @{ Account = "Agencia Espacial Continental (demo)"; Name = "Segmento terreno vigilancia espacial"; StageName = "Closed Lost"; Amount = 11000000; CloseDate = "2026-10-31"; Probability = 0 }
)

$accIds = @{}
foreach ($a in $accounts) { $accIds[$a.Name] = New-SfRecord "Account" $a; Write-Host "Cuenta: $($a.Name)" }
foreach ($acc in $contacts.Keys) { foreach ($c in $contacts[$acc]) { $c.AccountId = $accIds[$acc]; New-SfRecord "Contact" $c | Out-Null; Write-Host "Contacto: $($c.FirstName) $($c.LastName)" } }
foreach ($o in $opps) {
    $rec = @{ Name = $o.Name; StageName = $o.StageName; Amount = $o.Amount; CloseDate = $o.CloseDate; Probability = $o.Probability; AccountId = $accIds[$o.Account] }
    New-SfRecord "Opportunity" $rec | Out-Null; Write-Host "Oportunidad: $($o.Name)"
}
Write-Host "Carga completada: $($accounts.Count) cuentas, $(($contacts.Values | % { $_.Count } | Measure-Object -Sum).Sum) contactos, $($opps.Count) oportunidades."
