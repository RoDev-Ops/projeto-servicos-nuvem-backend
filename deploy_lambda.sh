#!/bin/bash

# =============================================================================
# Script de Deploy para AWS Lambda com Dependências
# =============================================================================
# Este script cria um pacote ZIP contendo a Lambda function e todas as 
# dependências necessárias para deploy na AWS Lambda
# =============================================================================

set -e  # Sair em caso de erro

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configurações
PACKAGE_NAME="lambda_movies_year.zip"
PACKAGE_DIR="lambda_package"
PYTHON_VERSION=$(python3 --version | cut -d' ' -f2 | cut -d'.' -f1-2)

echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     AWS Lambda Deployment Package Creator                 ║${NC}"
echo -e "${BLUE}║     Movies Current Year Function                           ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Verificar se Python 3 está instalado
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}❌ Python 3 não encontrado. Por favor, instale Python 3.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Python versão: $PYTHON_VERSION${NC}"

# Verificar se pip está instalado
if ! command -v pip3 &> /dev/null; then
    echo -e "${RED}❌ pip3 não encontrado. Por favor, instale pip3.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ pip3 encontrado${NC}"
echo ""

# Limpar arquivos antigos
echo -e "${YELLOW}🧹 Limpando arquivos antigos...${NC}"
if [ -d "$PACKAGE_DIR" ]; then
    rm -rf "$PACKAGE_DIR"
    echo -e "${GREEN}  ✓ Diretório $PACKAGE_DIR removido${NC}"
fi

if [ -f "$PACKAGE_NAME" ]; then
    rm "$PACKAGE_NAME"
    echo -e "${GREEN}  ✓ Arquivo $PACKAGE_NAME removido${NC}"
fi
echo ""

# Criar diretório do pacote
echo -e "${YELLOW}📁 Criando diretório do pacote...${NC}"
mkdir "$PACKAGE_DIR"
echo -e "${GREEN}  ✓ Diretório criado${NC}"
echo ""

# Instalar dependências
echo -e "${YELLOW}📦 Instalando dependências Python...${NC}"
echo -e "${BLUE}   Isso pode levar alguns minutos...${NC}"

# Verificar se existe requirements específico para Lambda
if [ -f "lambda_requirements.txt" ]; then
    REQUIREMENTS_FILE="lambda_requirements.txt"
    echo -e "${GREEN}  ✓ Usando lambda_requirements.txt${NC}"
else
    echo -e "${RED}  ❌ lambda_requirements.txt não encontrado!${NC}"
    exit 1
fi

# Instalar pacotes com plataforma específica do Lambda (Python 3.13 on Amazon Linux 2023)
echo -e "${BLUE}  📦 Instalando para plataforma: manylinux2014_x86_64${NC}"
pip3 install -r "$REQUIREMENTS_FILE" -t "$PACKAGE_DIR" \
    --platform manylinux2014_x86_64 \
    --only-binary=:all: \
    --implementation cp \
    --python-version 3.13 \
    --upgrade \
    --quiet

if [ $? -eq 0 ]; then
    echo -e "${GREEN}  ✓ Dependências instaladas com sucesso${NC}"
else
    echo -e "${RED}  ❌ Erro ao instalar dependências${NC}"
    exit 1
fi
echo ""

# Copiar arquivos da aplicação
echo -e "${YELLOW}📋 Copiando arquivos da aplicação...${NC}"

# Copiar lambda_function.py
if [ -f "lambda_function.py" ]; then
    cp lambda_function.py "$PACKAGE_DIR/"
    echo -e "${GREEN}  ✓ lambda_function.py copiado${NC}"
else
    echo -e "${RED}  ❌ lambda_function.py não encontrado!${NC}"
    exit 1
fi

# Copiar diretório entities
if [ -d "entities" ]; then
    cp -r entities "$PACKAGE_DIR/"
    echo -e "${GREEN}  ✓ Diretório entities/ copiado${NC}"
else
    echo -e "${RED}  ❌ Diretório entities/ não encontrado!${NC}"
    exit 1
fi

# Copiar diretório database
if [ -d "database" ]; then
    cp -r database "$PACKAGE_DIR/"
    echo -e "${GREEN}  ✓ Diretório database/ copiado${NC}"
else
    echo -e "${RED}  ❌ Diretório database/ não encontrado!${NC}"
    exit 1
fi
echo ""

# Otimizar pacote (remover arquivos desnecessários)
echo -e "${YELLOW}⚡ Otimizando pacote...${NC}"

cd "$PACKAGE_DIR"

# Remover __pycache__
find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
echo -e "${GREEN}  ✓ __pycache__ removidos${NC}"

# Remover arquivos .pyc e .pyo
find . -type f -name "*.pyc" -delete 2>/dev/null || true
find . -type f -name "*.pyo" -delete 2>/dev/null || true
echo -e "${GREEN}  ✓ Arquivos .pyc/.pyo removidos${NC}"

# Remover diretórios de teste
find . -type d -name "tests" -exec rm -rf {} + 2>/dev/null || true
find . -type d -name "test" -exec rm -rf {} + 2>/dev/null || true
echo -e "${GREEN}  ✓ Diretórios de teste removidos${NC}"

# Remover .dist-info (metadados de pacotes)
find . -type d -name "*.dist-info" -exec rm -rf {} + 2>/dev/null || true
echo -e "${GREEN}  ✓ Metadados de pacotes removidos${NC}"

# Remover arquivos .so.dSYM (símbolos de debug do macOS)
find . -name "*.so.dSYM" -exec rm -rf {} + 2>/dev/null || true

cd ..
echo ""

# Criar arquivo ZIP
echo -e "${YELLOW}📦 Criando arquivo ZIP...${NC}"
cd "$PACKAGE_DIR"
zip -r ../"$PACKAGE_NAME" . -q

if [ $? -eq 0 ]; then
    echo -e "${GREEN}  ✓ Arquivo ZIP criado com sucesso${NC}"
else
    echo -e "${RED}  ❌ Erro ao criar arquivo ZIP${NC}"
    cd ..
    exit 1
fi

cd ..
echo ""

# Limpar diretório temporário
echo -e "${YELLOW}🧹 Limpando arquivos temporários...${NC}"
rm -rf "$PACKAGE_DIR"
echo -e "${GREEN}  ✓ Diretório temporário removido${NC}"
echo ""

# Mostrar informações do pacote
PACKAGE_SIZE=$(du -h "$PACKAGE_NAME" | cut -f1)
PACKAGE_SIZE_BYTES=$(stat -f%z "$PACKAGE_NAME" 2>/dev/null || stat -c%s "$PACKAGE_NAME" 2>/dev/null)
PACKAGE_SIZE_MB=$(echo "scale=2; $PACKAGE_SIZE_BYTES / 1048576" | bc)

echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                PACOTE CRIADO COM SUCESSO!                  ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}📦 Arquivo: ${YELLOW}$PACKAGE_NAME${NC}"
echo -e "${GREEN}📊 Tamanho: ${YELLOW}$PACKAGE_SIZE ($PACKAGE_SIZE_MB MB)${NC}"
echo ""

# Verificar tamanho do pacote (Lambda tem limite de 50MB zipado, 250MB descompactado)
if (( $(echo "$PACKAGE_SIZE_MB > 50" | bc -l) )); then
    echo -e "${RED}⚠️  AVISO: O pacote excede 50MB (limite de upload direto)${NC}"
    echo -e "${YELLOW}   Você precisará fazer upload via S3${NC}"
    echo ""
fi

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${YELLOW}📋 PRÓXIMOS PASSOS:${NC}"
echo ""
echo -e "${GREEN}1. Via AWS Console (para pacotes < 50MB):${NC}"
echo -e "   • Acesse https://console.aws.amazon.com/lambda"
echo -e "   • Selecione ou crie sua função Lambda"
echo -e "   • Clique em 'Upload from' → '.zip file'"
echo -e "   • Selecione o arquivo $PACKAGE_NAME"
echo ""
echo -e "${GREEN}2. Via AWS CLI:${NC}"
echo -e "   ${BLUE}aws lambda update-function-code \\${NC}"
echo -e "   ${BLUE}    --function-name movies-current-year \\${NC}"
echo -e "   ${BLUE}    --zip-file fileb://$PACKAGE_NAME${NC}"
echo ""
echo -e "${GREEN}3. Via S3 (para pacotes > 50MB):${NC}"
echo -e "   ${BLUE}# Upload para S3${NC}"
echo -e "   ${BLUE}aws s3 cp $PACKAGE_NAME s3://seu-bucket/lambda/${NC}"
echo ""
echo -e "   ${BLUE}# Deploy do S3${NC}"
echo -e "   ${BLUE}aws lambda update-function-code \\${NC}"
echo -e "   ${BLUE}    --function-name movies-current-year \\${NC}"
echo -e "   ${BLUE}    --s3-bucket seu-bucket \\${NC}"
echo -e "   ${BLUE}    --s3-key lambda/$PACKAGE_NAME${NC}"
echo ""
echo -e "${YELLOW}⚙️  NÃO ESQUEÇA DE CONFIGURAR:${NC}"
echo -e "   • Variável de ambiente: ${BLUE}DB_URL${NC}"
echo -e "   • Timeout: ${BLUE}30 segundos ou mais${NC}"
echo -e "   • Memória: ${BLUE}512 MB (recomendado)${NC}"
echo -e "   • VPC: ${BLUE}Se o banco estiver em VPC privada${NC}"
echo -e "   • IAM Role: ${BLUE}Permissões para VPC e CloudWatch${NC}"
echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""
