<%@ Page Language="C#" %>
<%--
  Seguridad en Redes - Tema 4.2 - Laboratorio IIS en WS02.
  Página DELIBERADAMENTE VULNERABLE para el laboratorio: no la publiques fuera de la red interna.
  Fallo: la única "validación" es el Content-Type que envía el cliente, que el atacante controla.
  Además, la carpeta uploads/ ejecuta código ASP.NET.
--%>
<script runat="server">
    protected void Subir(object sender, EventArgs e)
    {
        if (!foto.HasFile) { resultado.Text = "Elige un fichero."; return; }

        string tipo = foto.PostedFile.ContentType;
        if (tipo != "image/jpeg" && tipo != "image/png")
        {
            resultado.Text = "Solo se admiten imágenes JPG o PNG.";
            return;
        }

        string nombre = System.IO.Path.GetFileName(foto.FileName);
        foto.SaveAs(Server.MapPath("~/uploads/") + nombre);
        resultado.Text = "Foto subida: <a href=\"uploads/" + Server.HtmlEncode(nombre) + "\">"
                       + Server.HtmlEncode(nombre) + "</a>";
    }
</script>
<!DOCTYPE html>
<html lang="es">
<head><meta charset="utf-8"><title>Portal del empleado - Foto de perfil</title></head>
<body style="font-family: sans-serif; max-width: 40em; margin: 2em auto;">
  <h2>Portal del empleado de CORP</h2>
  <p>Sube tu foto de perfil (JPG o PNG).</p>
  <form runat="server">
    <asp:FileUpload ID="foto" runat="server" />
    <asp:Button Text="Subir" OnClick="Subir" runat="server" />
    <p><asp:Literal ID="resultado" runat="server" /></p>
  </form>
</body>
</html>
