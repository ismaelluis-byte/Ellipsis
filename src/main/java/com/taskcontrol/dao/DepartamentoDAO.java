package com.taskcontrol.dao;

import com.taskcontrol.model.Departamento;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DepartamentoDAO {

    /* ── Listar todos ── */
    public List<Departamento> listarTodos() throws SQLException {
        List<Departamento> lista = new ArrayList<>();
        String sql = "SELECT id, nome FROM departamentos ORDER BY nome";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next())
                lista.add(new Departamento(rs.getInt("id"), rs.getString("nome")));
        }
        return lista;
    }

    /* ── Buscar por ID ── */
    public Departamento buscarPorId(int id) throws SQLException {
        String sql = "SELECT id, nome FROM departamentos WHERE id = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next())
                    return new Departamento(rs.getInt("id"), rs.getString("nome"));
            }
        }
        return null;
    }

    /* ── Inserir ── */
    public void inserir(Departamento dep) throws SQLException {
        String sql = "INSERT INTO departamentos (nome) VALUES (?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, dep.getNome().trim());
            ps.executeUpdate();
        }
    }

    /* ── Actualizar ── */
    public void actualizar(Departamento dep) throws SQLException {
        String sql = "UPDATE departamentos SET nome = ? WHERE id = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, dep.getNome().trim());
            ps.setInt(2, dep.getId());
            ps.executeUpdate();
        }
    }

    /* ── Eliminar (só se não houver utilizadores nem atividades ligados) ── */
    public boolean eliminar(int id) throws SQLException {
        // Verificar dependências
        String chk = "SELECT COUNT(*) FROM utilizadores WHERE departamento_id = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(chk)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next() && rs.getInt(1) > 0) return false; // tem utilizadores
            }
        }
        String chk2 = "SELECT COUNT(*) FROM atividades WHERE departamento_id = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(chk2)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next() && rs.getInt(1) > 0) return false; // tem atividades
            }
        }
        String sql = "DELETE FROM departamentos WHERE id = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
        return true;
    }

    /* ── Verificar nome duplicado ── */
    public boolean nomeExiste(String nome, int excluirId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM departamentos WHERE LOWER(nome) = LOWER(?) AND id <> ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, nome.trim());
            ps.setInt(2, excluirId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }
}
