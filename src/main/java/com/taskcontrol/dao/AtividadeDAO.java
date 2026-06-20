package com.taskcontrol.dao;

import com.taskcontrol.model.Atividade;
import com.taskcontrol.model.EstadoAtividade;
import com.taskcontrol.model.RelatorioFuncionario;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class AtividadeDAO {

    // ---------------------------------------------------------------
    // LISTAGENS
    // ---------------------------------------------------------------

    public List<Atividade> listarTodas() throws SQLException {
        return listar("ORDER BY a.criado_em DESC", null);
    }

    public List<Atividade> listarPorFuncionario(int funcionarioId) throws SQLException {
        return listar("WHERE a.funcionario_id = ? ORDER BY a.criado_em DESC", funcionarioId);
    }

    public Optional<Atividade> procurarPorId(int id) throws SQLException {
        String sql = baseSelect() + " WHERE a.id = ?";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(mapear(resultSet));
                }
            }
        }
        return Optional.empty();
    }

    // ---------------------------------------------------------------
    // RELATÓRIOS — usados pelo RelatorioService (só ADMIN acede)
    // ---------------------------------------------------------------

    /**
     * Devolve o resumo de atividades de TODOS os funcionários num dado mês/ano.
     * Se mes=0, agrega o ano inteiro.
     *
     * @param ano  ex: 2025
     * @param mes  1–12 para filtro mensal; 0 para o ano inteiro
     */
    public List<RelatorioFuncionario> relatorioAgregado(int ano, int mes) throws SQLException {
        boolean filtraMes = mes > 0;

        String sql = """
                SELECT
                    f.id                                        AS funcionario_id,
                    f.nome                                      AS funcionario_nome,
                    d.nome                                      AS departamento_nome,
                    COUNT(*)                                    AS total,
                    SUM(CASE WHEN a.estado = 'CONCLUIDO' THEN 1 ELSE 0 END) AS concluidas,
                    SUM(CASE WHEN a.estado = 'EM_CURSO'  THEN 1 ELSE 0 END) AS em_curso
                FROM atividades a
                JOIN utilizadores f ON f.id = a.funcionario_id
                LEFT JOIN departamentos d ON d.id = f.departamento_id
                WHERE EXTRACT(YEAR FROM a.data_inicio) = ?
                """ + (filtraMes ? "  AND EXTRACT(MONTH FROM a.data_inicio) = ?\n" : "") + """
                GROUP BY f.id, f.nome, d.nome
                ORDER BY f.nome
                """;

        List<RelatorioFuncionario> resultado = new ArrayList<>();

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, ano);
            if (filtraMes) {
                statement.setInt(2, mes);
            }
            try (ResultSet rs = statement.executeQuery()) {
                while (rs.next()) {
                    RelatorioFuncionario r = new RelatorioFuncionario();
                    r.setFuncionarioId(rs.getInt("funcionario_id"));
                    r.setFuncionarioNome(rs.getString("funcionario_nome"));
                    r.setDepartamentoNome(rs.getString("departamento_nome"));
                    r.setTotal(rs.getInt("total"));
                    r.setConcluidas(rs.getInt("concluidas"));
                    r.setEmCurso(rs.getInt("em_curso"));
                    resultado.add(r);
                }
            }
        }
        return resultado;
    }

    /**
     * Devolve as atividades detalhadas de UM funcionário num dado mês/ano.
     * Se mes=0, devolve o ano inteiro.
     */
    public List<Atividade> listarPorFuncionarioEPeriodo(int funcionarioId, int ano, int mes) throws SQLException {
        boolean filtraMes = mes > 0;

        String condicao = "WHERE a.funcionario_id = ? AND EXTRACT(YEAR FROM a.data_inicio) = ?"
                + (filtraMes ? " AND EXTRACT(MONTH FROM a.data_inicio) = ?" : "")
                + " ORDER BY a.data_inicio DESC";

        String sql = baseSelect() + " " + condicao;

        List<Atividade> atividades = new ArrayList<>();

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, funcionarioId);
            statement.setInt(2, ano);
            if (filtraMes) {
                statement.setInt(3, mes);
            }
            try (ResultSet rs = statement.executeQuery()) {
                while (rs.next()) {
                    atividades.add(mapear(rs));
                }
            }
        }
        return atividades;
    }

    // ---------------------------------------------------------------
    // CRUD
    // ---------------------------------------------------------------

    public void criar(Atividade atividade) throws SQLException {
        String sql = """
                INSERT INTO atividades
                    (departamento_id, funcionario_id, supervisor_id, atividade,
                     data_inicio, data_conclusao, estado, observacoes)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """;

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            preencherStatement(atividade, statement);
            statement.executeUpdate();
        }
    }

    public void atualizar(Atividade atividade) throws SQLException {
        String sql = """
                UPDATE atividades
                SET departamento_id = ?, funcionario_id = ?, supervisor_id = ?, atividade = ?,
                    data_inicio = ?, data_conclusao = ?, estado = ?, observacoes = ?,
                    atualizado_em = CURRENT_TIMESTAMP
                WHERE id = ?
                """;

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            preencherStatement(atividade, statement);
            statement.setInt(9, atividade.getId());
            statement.executeUpdate();
        }
    }

    /**
     * Actualização parcial: apenas estado + data_conclusao + observacoes.
     * Usado exclusivamente pelo FUNCIONARIO — não toca nos outros campos.
     */
    public void atualizarEstado(int id, EstadoAtividade estado, java.time.LocalDate dataConclusao, String observacoes) throws SQLException {
        String sql = """
                UPDATE atividades
                SET estado = ?, data_conclusao = ?, observacoes = ?,
                    atualizado_em = CURRENT_TIMESTAMP
                WHERE id = ?
                """;

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, estado.name());
            if (dataConclusao == null) {
                statement.setObject(2, null);
            } else {
                statement.setDate(2, Date.valueOf(dataConclusao));
            }
            statement.setString(3, observacoes);
            statement.setInt(4, id);
            statement.executeUpdate();
        }
    }

    public void eliminar(int id) throws SQLException {
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(
                     "DELETE FROM atividades WHERE id = ?")) {
            statement.setInt(1, id);
            statement.executeUpdate();
        }
    }

    // ---------------------------------------------------------------
    // PRIVADOS
    // ---------------------------------------------------------------

    private List<Atividade> listar(String extraSql, Integer parametro) throws SQLException {
        List<Atividade> atividades = new ArrayList<>();
        String sql = baseSelect() + " " + extraSql;

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            if (parametro != null) {
                statement.setInt(1, parametro);
            }
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    atividades.add(mapear(resultSet));
                }
            }
        }
        return atividades;
    }

    private String baseSelect() {
        return """
                SELECT a.*,
                       d.nome AS departamento_nome,
                       f.nome AS funcionario_nome,
                       s.nome AS supervisor_nome
                FROM atividades a
                JOIN departamentos d ON d.id = a.departamento_id
                JOIN utilizadores f ON f.id = a.funcionario_id
                LEFT JOIN utilizadores s ON s.id = a.supervisor_id
                """;
    }

    private void preencherStatement(Atividade atividade, PreparedStatement statement) throws SQLException {
        statement.setInt(1, atividade.getDepartamentoId());
        statement.setInt(2, atividade.getFuncionarioId());
        if (atividade.getSupervisorId() == null) {
            statement.setObject(3, null);
        } else {
            statement.setInt(3, atividade.getSupervisorId());
        }
        statement.setString(4, atividade.getAtividade());
        statement.setDate(5, Date.valueOf(atividade.getDataInicio()));
        if (atividade.getDataConclusao() == null) {
            statement.setObject(6, null);
        } else {
            statement.setDate(6, Date.valueOf(atividade.getDataConclusao()));
        }
        statement.setString(7, atividade.getEstado().name());
        statement.setString(8, atividade.getObservacoes());
    }

    private Atividade mapear(ResultSet resultSet) throws SQLException {
        Atividade atividade = new Atividade();
        atividade.setId(resultSet.getInt("id"));
        atividade.setDepartamentoId(resultSet.getInt("departamento_id"));
        atividade.setDepartamentoNome(resultSet.getString("departamento_nome"));
        atividade.setFuncionarioId(resultSet.getInt("funcionario_id"));
        atividade.setFuncionarioNome(resultSet.getString("funcionario_nome"));
        int supervisorId = resultSet.getInt("supervisor_id");
        atividade.setSupervisorId(resultSet.wasNull() ? null : supervisorId);
        atividade.setSupervisorNome(resultSet.getString("supervisor_nome"));
        atividade.setAtividade(resultSet.getString("atividade"));
        atividade.setDataInicio(resultSet.getDate("data_inicio").toLocalDate());
        Date dataConclusao = resultSet.getDate("data_conclusao");
        atividade.setDataConclusao(dataConclusao == null ? null : dataConclusao.toLocalDate());
        atividade.setEstado(EstadoAtividade.valueOf(resultSet.getString("estado")));
        atividade.setObservacoes(resultSet.getString("observacoes"));
        return atividade;
    }
}