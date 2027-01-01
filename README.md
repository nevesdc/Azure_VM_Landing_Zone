\# Azure VM Landing Zone (Terraform)



Provisionamento modular e reproduzível de uma \*\*Landing Zone para VM Linux no Microsoft Azure\*\* utilizando \*\*Terraform\*\*, com separação de responsabilidades em 6 módulos customizados, backend remoto desacoplado com autenticação Entra ID, armazenamento de credenciais no Azure Key Vault com RBAC e regra de firewall (NSG) restrita ao IP público de origem (`/32`) e ao IP privado dinâmico da instância.



\---



\## Arquitetura e Recursos Provisionados



O projeto provisiona \*\*12 recursos gerenciados\*\* organizados em \*\*6 módulos locais\*\* que se comunicam exclusivamente por meio de `outputs.tf`:



| Módulo | Recursos Provisionados | Papel na Arquitetura |

| :--- | :--- | :--- |

| `resource\_group` | `azurerm\_resource\_group` | Agrupamento lógico e região base dos recursos |

| `network` | `azurerm\_virtual\_network`, `azurerm\_subnet` | Rede virtual (`10.10.0.0/16`) e sub-rede dedicada (`10.10.1.0/24`) |

| `public\_ip` | `azurerm\_public\_ip` | Endereço IPv4 público para acesso administrativo à VM |

| `key\_vault` | `azurerm\_key\_vault`, `azurerm\_role\_assignment`, `azurerm\_key\_vault\_secret` | Cofre com RBAC, atribuição opcional de \*Key Vault Secrets Officer\* e gravação segura da senha administrativa |

| `linux\_vm` | `azurerm\_network\_interface`, `azurerm\_linux\_virtual\_machine` | Interface de rede e VM Ubuntu 24.04 LTS (`Standard\_B2s` por padrão) |

| `nsg` | `azurerm\_network\_security\_group`, `azurerm\_network\_security\_rule`, `azurerm\_subnet\_network\_security\_group\_association` | Regra `allow-ssh-vm` (prioridade `1001`, TCP `22`) e associação condicional à subnet via booleano explícito |



\### Fluxo de Dependências e Boas Práticas Aplicadas



\* \*\*Encadeamento via Outputs:\*\* o IP privado alocado dinamicamente na NIC (`module.linux\_vm.private\_ip\_address`) é injetado automaticamente como destino da regra SSH no módulo `nsg`.

\* \*\*Controle de `count` previsível no `plan`:\*\* a associação do NSG à subnet utiliza a variável booleana explícita `associate\_with\_subnet` (evitando erros de `count` dependente de IDs ainda não criados no primeiro `plan`).

\* \*\*Backend Remoto Desacoplado:\*\* o arquivo `providers.tf` mantém `backend "azurerm" {}` vazio para que as informações de Storage Account e container sejam fornecidas externamente via `-backend-config=backend.hcl`.

\* \*\*Zero Segredos no Código:\*\* autenticação no Azure via Service Principal (`ARM\_\*` em memória, com `use\_cli = false`) e senha da VM injetada via variável de ambiente `TF\_VAR\_vm\_admin\_password` (marcada como `sensitive = true`).

\* \*\*Sufixo configurável no Key Vault:\*\* suporte a `key\_vault\_name\_suffix` (4 dígitos) para contornar colisões globais de nomes (`409 VaultAlreadyExists`) ou retenção em \*Soft Delete\*.



\---



\## Estrutura do Projeto



```text

Azure\_VM\_Landing\_Zone/

├── main.tf                       # Orquestração dos 6 módulos

├── providers.tf                  # Configuração do provider azurerm e backend parcial

├── variables.tf                  # Declaração das variáveis de entrada da raiz

├── outputs.tf                    # Outputs consolidados da infraestrutura

├── .terraform.lock.hcl           # Lock de versões e hashes do provider

├── backend.hcl.example           # Modelo de configuração do backend remoto

├── terraform.tfvars.example      # Modelo de variáveis de entrada

├── .gitignore                    # Exclusão de states, tfvars reais, planos e .terraform/

├── README.md

└── modules/

&#x20;   ├── resource\_group/           # main.tf, variables.tf, outputs.tf

&#x20;   ├── network/                  # main.tf, variables.tf, outputs.tf

&#x20;   ├── public\_ip/                # main.tf, variables.tf, outputs.tf

&#x20;   ├── key\_vault/                # main.tf, variables.tf, outputs.tf

&#x20;   ├── linux\_vm/                 # main.tf, variables.tf, outputs.tf

&#x20;   └── nsg/                      # main.tf, variables.tf, outputs.tf

```



\---



\## Pré-requisitos



\* \*\*Terraform CLI\*\* instalado e disponível no `PATH`.

\* \*\*Azure CLI (`az`)\*\* instalado (utilizado para auditoria pós-execução e validações opcionais).

\* \*\*Service Principal no Microsoft Entra ID\*\* com permissões adequadas na assinatura alvo:

&#x20; \* Criação dos recursos na assinatura (ex.: `Contributor`).

&#x20; \* Permissão para criar atribuições RBAC no Key Vault (ex.: `User Access Administrator` ou `Owner`) caso `assign\_key\_vault\_secrets\_officer\_role = true`.

&#x20; \* Permissão `Storage Blob Data Contributor` no container da Storage Account de backend remoto.

\* \*\*Storage Account + Container pré-existentes\*\* no Azure para armazenamento do arquivo `.tfstate`.



\---



\## Como Utilizar



\### 1. Clonar o repositório e preparar os arquivos locais



```powershell

git clone \[https://github.com/nevesdc/Azure\_VM\_Landing\_Zone.git](https://github.com/nevesdc/Azure\_VM\_Landing\_Zone.git)

Set-Location .\\Azure\_VM\_Landing\_Zone



Copy-Item .\\backend.hcl.example .\\backend.hcl

Copy-Item .\\terraform.tfvars.example .\\terraform.tfvars

```



Edite os dois arquivos locais (ambos ignorados pelo `.gitignore`):



\* \*\*`backend.hcl`\*\*: informe o Resource Group, o nome da Storage Account e o container onde o state será armazenado.

\* \*\*`terraform.tfvars`\*\*: ajuste os nomes desejados, defina 4 dígitos em `key\_vault\_name\_suffix` (para unicidade global) e preencha `allowed\_ssh\_source\_cidr` com o seu IP público atual no formato `/32`.



Para descobrir seu IP público atual no PowerShell:



```powershell

$MyPublicIp = (Invoke-RestMethod -Uri "\[https://api.ipify.org](https://api.ipify.org)").Trim()

Write-Host "$MyPublicIp/32"

```



\### 2. Carregar credenciais e senha da VM na memória da sessão (PowerShell)



```powershell

$env:ARM\_SUBSCRIPTION\_ID      = "<SEU\_SUBSCRIPTION\_ID>"

$env:ARM\_TENANT\_ID            = "<SEU\_TENANT\_ID>"

$env:ARM\_CLIENT\_ID            = "<SEU\_SERVICE\_PRINCIPAL\_APP\_ID>"

$env:ARM\_CLIENT\_SECRET        = Read-Host -Prompt "Client Secret do Service Principal" -MaskInput

$env:TF\_VAR\_vm\_admin\_password = Read-Host -Prompt "Senha administrativa da VM (min. 12 chars, complexa)" -MaskInput

```



> A validação da variável de senha no módulo `linux\_vm` exige no mínimo \*\*12 caracteres\*\*, contendo letras maiúsculas, minúsculas, números e caracteres especiais.



\### 3. Inicializar, validar, planejar e provisionar



```powershell

terraform init -backend-config=backend.hcl

terraform fmt -recursive -check

terraform validate

terraform plan

terraform apply

```



Após a conclusão do `terraform apply` (`12 added`), valide a idempotência e teste o acesso SSH:



```powershell

\# Deve retornar "No changes. Your infrastructure matches the configuration."

terraform plan



\# Testa a porta 22 liberada no NSG e exibe o comando SSH pronto

$VmPublicIp = terraform output -raw vm\_public\_ip\_address

Test-NetConnection -ComputerName $VmPublicIp -Port 22

terraform output -raw ssh\_connection\_command

```



\### 4. Destruir o ambiente e evitar custos residuais



```powershell

$KvName = terraform output -raw key\_vault\_name

terraform destroy

```



Após o `terraform destroy` (`12 destroyed`), audite se não restou nenhum recurso faturável ou cofre retido em \*Soft Delete\*:



```powershell

az group exists --name rg-tflab01

az resource list --resource-type "Microsoft.Compute/disks" -o table

az resource list --resource-type "Microsoft.Network/publicIPAddresses" -o table

az keyvault list-deleted --resource-type vault -o table

```



Limpe também as variáveis sensíveis da sessão do PowerShell ao encerrar:



```powershell

Remove-Item Env:TF\_VAR\_vm\_admin\_password, Env:ARM\_CLIENT\_SECRET -ErrorAction SilentlyContinue

```



\---



\## Variáveis de Entrada (Raiz)



| Variável | Tipo | Padrão / Exemplo | Descrição |

| :--- | :--- | :--- | :--- |

| `location` | `string` | `"eastus"` | Região do Azure para provisionamento |

| `resource\_group\_name` | `string` | `"rg-tflab01"` | Nome do Resource Group |

| `vnet\_name` | `string` | `"vnet-tflab01"` | Nome da Virtual Network |

| `vnet\_address\_space` | `list(string)` | `\["10.10.0.0/16"]` | Blocos CIDR da Virtual Network |

| `subnet\_name` | `string` | `"sub-tflab01"` | Nome da Subnet |

| `subnet\_address\_prefixes` | `list(string)` | `\["10.10.1.0/24"]` | Prefixos CIDR da Subnet |

| `public\_ip\_name` | `string` | `"pip-tflinux01"` | Nome do Public IP |

| `key\_vault\_name` | `string` | `"kv-tflab01"` | Nome base do Azure Key Vault |

| `key\_vault\_name\_suffix` | `string` | `""` / `"1234"` | Sufixo opcional de 4 dígitos para unicidade global do Key Vault |

| `assign\_key\_vault\_secrets\_officer\_role` | `bool` | `true` | Atribui a role \*Key Vault Secrets Officer\* à identidade atual |

| `vm\_password\_secret\_name` | `string` | `"vm-admin-password"` | Nome do segredo armazenado no Key Vault |

| `vm\_name` | `string` | `"tflinux01"` | Nome da VM Linux (1 a 64 caracteres) |

| `vm\_size` | `string` | `"Standard\_B2s"` | SKU da VM Linux |

| `vm\_admin\_username` | `string` | `"azureuser"` | Usuário administrador (não permite `root`, `admin` ou `administrator`) |

| `vm\_admin\_password` | `string` \*(sensitive)\* | Via `TF\_VAR\_\*` | Senha da VM (mínimo 12 caracteres, maiúscula, minúscula, número e especial) |

| `vm\_private\_ip\_allocation` | `string` | `"Dynamic"` | Alocação do IP privado da NIC (`Dynamic` ou `Static`) |

| `nsg\_name` | `string` | `"nsg-tflab01"` | Nome do Network Security Group |

| `allowed\_ssh\_source\_cidr` | `string` | `"<SEU\_IP>/32"` | CIDR de origem autorizado na regra SSH (porta 22) |

| `tags` | `map(string)` | `{}` | Mapa de tags aplicadas aos recursos |



\---



\## Outputs



| Output | Descrição |

| :--- | :--- |

| `resource\_group\_name` | Nome do Resource Group provisionado |

| `vnet\_name` | Nome da Virtual Network criada |

| `subnet\_name` | Nome da Subnet criada |

| `key\_vault\_name` | Nome final do Key Vault (incluindo sufixo, se definido) |

| `key\_vault\_uri` | URI do Azure Key Vault |

| `vm\_name` | Nome da VM Linux provisionada |

| `vm\_private\_ip\_address` | Endereço IP privado atribuído à NIC da VM |

| `vm\_public\_ip\_address` | Endereço IP público atribuído à VM |

| `nsg\_name` | Nome do Network Security Group criado |

| `ssh\_connection\_command` | Comando pronto para conexão SSH (`ssh <usuario>@<ip\_publico>`) |



\---



\## Observações de Segurança e Evolução



\* Este projeto foi estruturado para fins de estudo, laboratório e referência modular de IaC no Azure.

\* Para ambientes produtivos, recomenda-se evoluir a autenticação da VM de senha para \*\*chave SSH\*\*, restringir o acesso ao \*\*Azure Bastion\*\* ou VPN (removendo o Public IP da VM) e habilitar \*Purge Protection\* e \*Private Endpoint\* no Key Vault.

