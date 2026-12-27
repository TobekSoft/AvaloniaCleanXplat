using System.Diagnostics.CodeAnalysis;
using Avalonia.Controls;
using Avalonia.Controls.Templates;
using MyApp.Views.Desktop.ViewModels.Base;

namespace MyApp.Views.Desktop;

[RequiresUnreferencedCode("ViewLocator uses reflection to resolve views from MyApp.Views.Desktop.")]
public class ViewLocator : IDataTemplate
{
    public Control? Build(object? param)
    {
        if (param is null) return null;

        // Maps MyApp.Views.Desktop.ViewModels.XxxViewModel → MyApp.Views.Desktop.Pages.XxxView
        var viewName = param.GetType().FullName!
            .Replace(".Views.Desktop.ViewModels.", ".Views.Desktop.Pages.", StringComparison.Ordinal)
            .Replace("ViewModel", "View", StringComparison.Ordinal);

        var type = typeof(ViewLocator).Assembly.GetType(viewName);

        if (type is not null)
            return (Control)Activator.CreateInstance(type)!;

        return new TextBlock { Text = $"View not found: {viewName}" };
    }

    public bool Match(object? data) => data is ViewModelBase;
}
