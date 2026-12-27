using CommunityToolkit.Mvvm.ComponentModel;
using MyApp.Views.Desktop.ViewModels.Base;

namespace MyApp.Views.Desktop.ViewModels;

public partial class MainViewModel : ViewModelBase
{
    [ObservableProperty]
    private string _greeting = "Welcome to MyApp!";
}
