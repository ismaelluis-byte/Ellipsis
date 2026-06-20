package com.taskcontrol.service;

import com.taskcontrol.dao.AtividadeDAO;
import com.taskcontrol.model.Atividade;
import com.taskcontrol.model.RelatorioFuncionario;

import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

public class RelatorioService {
    private final AtividadeDAO atividadeDAO = new AtividadeDAO();

    /**
     * Resumo agregado de todos os funcionários.
     *
     * @param ano  ano a filtrar (ex: 2025)
     * @param mes  1–12 para mensal; 0 para o ano completo
     */
    public List<RelatorioFuncionario> resumoGeral(int ano, int mes) throws SQLException {
        return atividadeDAO.relatorioAgregado(ano, mes);
    }

    /**
     * Detalhe das atividades de um funcionário específico.
     *
     * @param funcionarioId id do funcionário
     * @param ano           ano a filtrar
     * @param mes           1–12 mensal; 0 para o ano completo
     */
    public List<Atividade> detalhesFuncionario(int funcionarioId, int ano, int mes) throws SQLException {
        return atividadeDAO.listarPorFuncionarioEPeriodo(funcionarioId, ano, mes);
    }

    /**
     * Ano actual como default para os filtros da UI.
     */
    public int anoAtual() {
        return LocalDate.now().getYear();
    }

    /**
     * Mês actual como default para os filtros da UI.
     */
    public int mesAtual() {
        return LocalDate.now().getMonthValue();
    }
}