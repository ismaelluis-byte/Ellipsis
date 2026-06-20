package com.taskcontrol.dao;

import com.taskcontrol.model.Perfil;
import com.taskcontrol.model.Utilizador;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class UtilizadorDAO {

    public Optional<Utilizador> procurarPorEmail(String email) throws SQLException {
        String sql = """
                SELECT u.*, d.nome AS departamento_nome
                FROM utilizadores u
                LEFT JOIN departamentos d ON d.id = u.departamento_id
                WHERE u.email = ? AND u.ativo = TRUE
                """;

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, email);

            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next()) {
                    return Optional.of(mapear(resultSet));
                }
            }
        }
        return Optional.empty();
    }

    public Optional<Utilizador> procurarPorId(int id) throws SQLException {
        String sql = """
                SELECT u.*, d.nome AS departamento_nome
                FROM utilizadores u
                LEFT JOIN departamentos d ON d.id = u.departamento_id
                WHERE u.id = ?
                """;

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

    public boolean emailJaExiste(String email, Integer ignorarId) throws SQLException {
        String sql = ignorarId != null
                ? "SELECT 1 FROM utilizadores WHERE email = ? AND id <> ?"
                : "SELECT 1 FROM utilizadores WHERE email = ?";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, email);
            if (ignorarId != null) {
                statement.setInt(2, ignorarId);
            }
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next();
            }
        }
    }

    public List<Utilizador> listarTodos() throws SQLException {
        List<Utilizador> utilizadores = new ArrayList<>();
        String sql = """
                SELECT u.*, d.nome AS departamento_nome
                FROM utilizadores u
                LEFT JOIN departamentos d ON d.id = u.departamento_id
                ORDER BY u.nome
                """;

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                utilizadores.add(mapear(resultSet));
            }
        }
        return utilizadores;
    }

    public void criar(Utilizador utilizador) throws SQLException {
        // 7 colunas: nome, email, senha_hash, perfil, cargo, departamento_id, ativo
        String sql = """
                INSERT INTO utilizadores (nome, email, senha_hash, perfil, cargo, departamento_id, ativo)
                VALUES (?, ?, ?, ?, ?, ?, TRUE)
                """;

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            // índice 1: nome
            statement.setString(1, utilizador.getNome());
            // índice 2: email
            statement.setString(2, utilizador.getEmail());
            // índice 3: senha_hash
            statement.setString(3, utilizador.getSenhaHash());
            // índice 4: perfil
            statement.setString(4, utilizador.getPerfil().name());
            // índice 5: cargo
            statement.setString(5, utilizador.getCargo());
            // índice 6: departamento_id (nullable)
            if (utilizador.getDepartamentoId() == null) {
                statement.setObject(6, null);
            } else {
                statement.setInt(6, utilizador.getDepartamentoId());
            }
            // ativo está hardcoded como TRUE no SQL — correcto

            statement.executeUpdate();

            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (keys.next()) {
                    utilizador.setId(keys.getInt(1));
                }
            }
        }
    }

    public void atualizar(Utilizador utilizador) throws SQLException {
        String sql = """
                UPDATE utilizadores
                SET nome = ?, email = ?, perfil = ?, cargo = ?, departamento_id = ?, ativo = ?,
                    atualizado_em = CURRENT_TIMESTAMP
                WHERE id = ?
                """;

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, utilizador.getNome());
            statement.setString(2, utilizador.getEmail());
            statement.setString(3, utilizador.getPerfil().name());
            statement.setString(4, utilizador.getCargo());
            if (utilizador.getDepartamentoId() == null) {
                statement.setObject(5, null);
            } else {
                statement.setInt(5, utilizador.getDepartamentoId());
            }
            statement.setBoolean(6, utilizador.isAtivo());
            statement.setInt(7, utilizador.getId());
            statement.executeUpdate();
        }
    }

    public void atualizarSenha(int id, String senhaHash) throws SQLException {
        String sql = "UPDATE utilizadores SET senha_hash = ?, atualizado_em = CURRENT_TIMESTAMP WHERE id = ?";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, senhaHash);
            statement.setInt(2, id);
            statement.executeUpdate();
        }
    }

    private Utilizador mapear(ResultSet resultSet) throws SQLException {
        Utilizador utilizador = new Utilizador();
        utilizador.setId(resultSet.getInt("id"));
        utilizador.setNome(resultSet.getString("nome"));
        utilizador.setEmail(resultSet.getString("email"));
        utilizador.setSenhaHash(resultSet.getString("senha_hash"));
        utilizador.setPerfil(Perfil.valueOf(resultSet.getString("perfil")));
        utilizador.setCargo(resultSet.getString("cargo"));
        int departamentoId = resultSet.getInt("departamento_id");
        utilizador.setDepartamentoId(resultSet.wasNull() ? null : departamentoId);
        utilizador.setDepartamentoNome(resultSet.getString("departamento_nome"));
        utilizador.setAtivo(resultSet.getBoolean("ativo"));
        return utilizador;
    }
}
