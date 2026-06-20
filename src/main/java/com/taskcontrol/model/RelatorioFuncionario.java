package com.taskcontrol.model;

/**
 * Objecto de transferência para o relatório de produtividade por funcionário.
 * Não é uma entidade persistida — é montado por queries de agregação no AtividadeDAO.
 */
public class RelatorioFuncionario {
    private int funcionarioId;
    private String funcionarioNome;
    private String departamentoNome;
    private int total;
    private int concluidas;
    private int emCurso;

    // percentagem calculada em tempo real
    public int getPercentagemConcluidas() {
        if (total == 0) return 0;
        return (int) Math.round((concluidas * 100.0) / total);
    }

    public int getFuncionarioId() { return funcionarioId; }
    public void setFuncionarioId(int funcionarioId) { this.funcionarioId = funcionarioId; }

    public String getFuncionarioNome() { return funcionarioNome; }
    public void setFuncionarioNome(String funcionarioNome) { this.funcionarioNome = funcionarioNome; }

    public String getDepartamentoNome() { return departamentoNome; }
    public void setDepartamentoNome(String departamentoNome) { this.departamentoNome = departamentoNome; }

    public int getTotal() { return total; }
    public void setTotal(int total) { this.total = total; }

    public int getConcluidas() { return concluidas; }
    public void setConcluidas(int concluidas) { this.concluidas = concluidas; }

    public int getEmCurso() { return emCurso; }
    public void setEmCurso(int emCurso) { this.emCurso = emCurso; }
}